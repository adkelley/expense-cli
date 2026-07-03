import ArgumentParser
import ExpenseCLI
import ExpenseOCR
import Foundation

@main
struct Expense: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "expense",
        abstract: "Import receipt data and standardize receipt filenames for expense reports.",
        subcommands: [Import.self, Standardize.self]
    )
}

struct Standardize: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract:
            "Standardize receipt filenames using OCR-derived category, vendor, date, and time."
    )

    @Argument(help: "Receipt file or directory to standardize.")
    var inputPath: String

    @Flag(help: "Preview filename changes without moving files.")
    var dryRun: Bool = false

    mutating func run() async throws {
        let receiptUrls = try ReceiptInput.receiptURLs(for: inputPath)
        var plannedRenames: [PlannedReceiptRename] = []
        var failedReceipts: [(url: URL, error: Error)] = []

        for receiptUrl in receiptUrls {
            do {
                let result = try await ReceiptOCR.importReceipt(from: receiptUrl)
                let plan = try ReceiptRenamePlan.plan(sourceURL: receiptUrl, result: result)
                plannedRenames.append(plan)
            } catch {
                failedReceipts.append((url: receiptUrl, error: error))
            }
        }

        // Check for batch collisions: two source files produce the same targetUrl
        let batchCollisions = ReceiptRenamePlan.batchCollisions(in: plannedRenames)
        let filesystemCollisions = ReceiptRenamePlan.filesystemCollisions(in: plannedRenames)
        let hasCollisions = !batchCollisions.isEmpty || !filesystemCollisions.isEmpty

        if hasCollisions {
            print("Collisions:")
            for plans in batchCollisions {
                guard let targetURL = plans.first?.targetURL else { continue }
                print("Batch collision: \(plans.count) items would be renamed to \(targetURL.path)")
                for plan in plans {
                    print("  - \(plan.sourceURL.path)")
                }
            }

            for plan in filesystemCollisions {
                print("Filesystem collision: \(plan.targetURL.path) already exists")
                print("  source: \(plan.sourceURL.path)")
            }
        }

        if !failedReceipts.isEmpty {
            if hasCollisions {
                print("")
            }
            print("Errors:")
            for failure in failedReceipts {
                print("Error reading \(failure.url.path): \(failure.error)")
            }
        }

        let collidingTargetPaths = Set(
            batchCollisions.flatMap { $0.map { $0.targetURL.standardizedFileURL.path } }
                + filesystemCollisions.map { $0.targetURL.standardizedFileURL.path }
        )
        let validRenames = plannedRenames.filter { plan in
            !collidingTargetPaths.contains(plan.targetURL.standardizedFileURL.path)
        }

        if dryRun {
            if hasCollisions || !failedReceipts.isEmpty {
                print("")
            }
            print("Planned changes:")
        }

        for rename in validRenames {
            if rename.isUnchanged {
                print("Unchanged \(rename.sourceURL.path)")
            } else if dryRun {
                print(
                    "  \(rename.sourceURL.lastPathComponent) -> \(rename.targetURL.lastPathComponent)"
                )
            } else {
                do {
                    try ReceiptRenamer.move(rename)
                    print(
                        "Standardized \(rename.sourceURL.lastPathComponent) -> \(rename.targetURL.lastPathComponent)"
                    )
                } catch {
                    print("Error standardizing \(rename.sourceURL.path): \(error)")
                }
            }
        }
    }
}

struct Import: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Extract receipt data into CSV expense rows."
    )

    static let defaultDropboxFolder = "/expense-receipts"

    @Argument(help: "Receipt file or directory to import.")
    var inputPath: String

    @Flag(
        help: "Print OCR lines and extracted JSON for one receipt. No CSV output will be generated."
    )
    var debugOcr: Bool = false

    @Option(
        name: .customLong("output-csv"),
        help: "CSV file to create or append to.")
    var outputPath: String?

    @Flag(help: "Upload receipts to Dropbox and write shared links to the CSV.")
    var dropboxShare: Bool = false

    @Option(help: "Dropbox folder for uploaded receipts.")
    var dropboxFolder: String = Self.defaultDropboxFolder

    func validate() throws {
        if !dropboxShare && dropboxFolder != Self.defaultDropboxFolder {
            throw ValidationError("--dropbox-folder requires --dropbox-share")
        }

        _ = try Self.normalizedDropboxFolderOrThrow(dropboxFolder)
    }

    mutating func run() async throws {
        let receiptURLs = try ReceiptInput.receiptURLs(for: inputPath)

        // This block is mainly for user debugging a single receipt OCR result
        if debugOcr {
            guard receiptURLs.count == 1, let receiptURL = receiptURLs.first else {
                throw ValidationError("--debug-ocr requires a single receipt URL")
            }
            let result = try await Self.importReceipt(at: receiptURL, debug: debugOcr)
            try Self.printJSON(result)
            return
        }
        guard let outputPath else {
            throw ValidationError("--output-csv is required unless --debug-ocr is used")
        }

        let client: DropboxClient?
        if dropboxShare {
            guard let token = ProcessInfo.processInfo.environment["DROPBOX_ACCESS_TOKEN"] else {
                fatalError("DROPBOX_ACCESS_TOKEN environment variable not set")
            }
            client = DropboxClient(accessToken: token)
        } else {
            client = nil
        }

        let dropboxFolder = try Self.normalizedDropboxFolderOrThrow(dropboxFolder)

        var rows: [ImportRow] = []
        for receiptURL in receiptURLs {
            if let client {
                do {
                    let link = try await Self.sharedReceiptURL(
                        for: receiptURL, client: client, dropboxFolder: dropboxFolder)
                    let row = await Self.importRow(for: receiptURL, receiptURL: link)
                    rows.append(row)
                } catch let error as DropboxError where error.isAuthenticationFailure {
                    throw ValidationError("Dropbox authentication failed: \(error.message)")
                } catch {
                    rows.append(ImportRow.init(file: receiptURL.path, error: "\(error)"))
                }
            } else {
                let row = await Self.importRow(for: receiptURL)
                rows.append(row)
            }
        }

        let outputURL = URL(fileURLWithPath: outputPath)
        try CSVWriter.write(rows: rows, to: outputURL)
        print("Wrote \(rows.count) rows to \(outputURL.lastPathComponent)")
        let reviewLines = ImportReview.summaryLines(for: rows)
        if !reviewLines.isEmpty {
            print("")
            print("Review needed:")
            for line in reviewLines {
                print(line)
            }
        }

    }

    static func normalizedDropboxFolderOrThrow(_ folder: String) throws -> String {
        guard let folder = DropboxPath.normalizedFolder(folder) else {
            throw ValidationError("--dropbox-folder cannot be an empty string")
        }

        return folder
    }

    static func importRow(for receiptURL: URL) async -> ImportRow {
        do {
            let result = try await importReceipt(at: receiptURL)
            return ImportRow.init(file: receiptURL.path, result: result)
        } catch {
            return ImportRow.init(file: receiptURL.path, error: "\(error)")
        }
    }

    static func importRow(for receiptURL: URL, receiptURL sharedReceiptURL: String?) async
        -> ImportRow
    {
        do {
            let result = try await importReceipt(at: receiptURL)
            if let sharedReceiptURL {
                return ImportRow.init(
                    file: receiptURL.path, result: result, receiptURL: sharedReceiptURL)
            }

            return ImportRow.init(file: receiptURL.path, result: result)
        } catch {
            return ImportRow.init(file: receiptURL.path, error: "\(error)")
        }
    }

    static func sharedReceiptURL(for receiptURL: URL, client: DropboxClient, dropboxFolder: String)
        async throws -> String
    {
        let path = try await client.upload(
            localFile: receiptURL,
            to: "\(dropboxFolder)/\(receiptURL.lastPathComponent)"
        )
        return try await client.createSharedLink(for: path)
    }

    static func importReceipt(at url: URL, debug: Bool = false) async throws -> ReceiptImportResult
    {
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw CocoaError(.fileNoSuchFile)
        }

        return try await ReceiptOCR.importReceipt(from: url, debug: debug)
    }

    static func printJSON(_ result: ReceiptImportResult) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        let jsonData = try encoder.encode(result)
        let jsonString = String(decoding: jsonData, as: UTF8.self)
        print(jsonString)
    }

}

struct ExpenseCLI {
}

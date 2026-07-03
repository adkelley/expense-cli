import CryptoKit
import ExpenseOCR
import Foundation

public struct PlannedReceiptRename: Equatable {
    public let sourceURL: URL
    public let targetURL: URL

    public var isUnchanged: Bool {
        sourceURL.standardizedFileURL == targetURL.standardizedFileURL
    }

    public init(sourceURL: URL, targetURL: URL) {
        self.sourceURL = sourceURL
        self.targetURL = targetURL
    }
}

public enum ReceiptRenamer {
    public static func move(_ plan: PlannedReceiptRename, fileManager: FileManager = .default)
        throws
    {
        try fileManager.moveItem(at: plan.sourceURL, to: plan.targetURL)
    }
}

public enum ReceiptRenamePlan {
    public static func plan(sourceURL: URL, result: ReceiptImportResult) throws
        -> PlannedReceiptRename
    {
        let contentHash = try shortContentHash(for: sourceURL)
        let newFilename = filename(
            for: result, originalExtension: sourceURL.pathExtension, contentHash: contentHash)
        let targetURL =
            sourceURL
            .deletingLastPathComponent()
            .appendingPathComponent(newFilename)

        return PlannedReceiptRename(sourceURL: sourceURL, targetURL: targetURL)
    }

    public static func batchCollisions(in plans: [PlannedReceiptRename])
        -> [[PlannedReceiptRename]]
    {
        Dictionary(grouping: plans.filter { !$0.isUnchanged }) { plan in
            plan.targetURL.standardizedFileURL.path
        }
        .values
        .filter { $0.count > 1 }
    }

    public static func filesystemCollisions(
        in plans: [PlannedReceiptRename],
        fileManager: FileManager = .default
    ) -> [PlannedReceiptRename] {
        plans.filter { plan in
            guard !plan.isUnchanged else { return false }
            return fileManager.fileExists(atPath: plan.targetURL.path)
        }
    }

    public static func filename(
        for result: ReceiptImportResult, originalExtension: String, contentHash: String
    )
        -> String
    {
        // build receipt_groundTransport_Uber_20260309T0840_a1b2c3d4.pdf
        let baseName = "receipt_"
        let kind =
            switch result.kind {
            case .rideshare: "groundTransport"
            case .businessService: "businessServices"
            case .airline: "airfare"
            case .hotel: "lodging"
            case .restaurant: "meals"
            case .unknown: "unknownCategory"
            }

        let vendor = filenameToken(from: result.vendor, fallback: "unknownVendor")
        let time = normalizedTime(from: result.time) ?? "unknownTime"
        let date = normalizedDate(from: result.date) ?? "unknownDate"

        return "\(baseName)\(kind)_\(vendor)_\(date)T\(time)_\(contentHash).\(originalExtension)"
    }

    public static func filenameToken(from text: String?, fallback: String) -> String {
        guard let text else { return fallback }

        let words =
            text
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }

        let token =
            words
            .map { word in
                if word == word.uppercased() {
                    return word.prefix(1).uppercased() + word.dropFirst().lowercased()
                }

                return word
            }
            .joined()

        return token.isEmpty ? fallback : token
    }

    public static func shortContentHash(for url: URL) throws -> String {
        let data = try Data(contentsOf: url)
        let digest = SHA256.hash(data: data)

        return
            digest
            .map { String(format: "%02x", $0) }
            .joined()
            .prefix(8)
            .description
    }

    private static func normalizedDate(from text: String?) -> String? {
        guard let text else { return nil }

        let datePattern = #"\b(\d{4})[/-](\d{1,2})[/-](\d{1,2})"#
        guard let regex = try? Regex(datePattern),
            let match = text.firstMatch(of: regex)
        else {
            return nil
        }

        let dateParts = String(text[match.range]).split { character in
            character == "-" || character == "/"
        }
        guard dateParts.count == 3 else { return nil }

        return "\(dateParts[0])\(dateParts[1])\(dateParts[2])"
    }

    private static func normalizedTime(from text: String?) -> String? {
        guard let text else { return nil }

        let timePattern = #"\b(\d{1,2}):(\d{2})"#
        guard let timeRegex = try? Regex(timePattern),
            let timeMatch = text.firstMatch(of: timeRegex)
        else {
            return nil
        }

        let timeParts = String(text[timeMatch.range]).split { character in
            character == ":"
        }
        guard timeParts.count == 2 else { return nil }

        return "\(timeParts[0])\(timeParts[1])"
    }
}

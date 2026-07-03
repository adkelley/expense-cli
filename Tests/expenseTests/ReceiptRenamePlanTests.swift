import ExpenseCLI
import ExpenseOCR
import Foundation
import Testing

@Test func buildReceiptRenameFilename() {
    let result = ReceiptImportResult(
        fileURL: URL(fileURLWithPath: ""),
        kind: .rideshare,
        vendor: "Uber",
        date: "2026-03-19",
        time: "08:40",
        total: Decimal(string: "20.95")
    )
    #expect(
        ReceiptRenamePlan.filename(
            for: result,
            originalExtension: "pdf",
            contentHash: "a1b2c3d4"
        )
            == "receipt_groundTransport_Uber_20260319T0840_a1b2c3d4.pdf"
    )
}

@Test func filenameTokenRemovesUnsafeCharactersAndTitleCasesAllCapsWords() {
    #expect(
        ReceiptRenamePlan.filenameToken(from: "Brickhouse Cafe & Bar", fallback: "unknownVendor")
            == "BrickhouseCafeBar"
    )
    #expect(
        ReceiptRenamePlan.filenameToken(from: "GRANSTA TOKYO", fallback: "unknownVendor")
            == "GranstaTokyo"
    )
}

@Test func filenameUsesPlaceholdersForMissingMetadata() {
    let result = ReceiptImportResult(
        fileURL: URL(fileURLWithPath: ""),
        kind: .unknown,
        vendor: nil,
        date: nil,
        time: nil,
        total: nil
    )

    #expect(
        ReceiptRenamePlan.filename(
            for: result,
            originalExtension: "jpeg",
            contentHash: "a1b2c3d4"
        )
            == "receipt_unknownCategory_unknownVendor_unknownDateTunknownTime_a1b2c3d4.jpeg"
    )
}

@Test func filenameUsesSemanticCategoryTokensForAllReceiptKinds() {
    let cases: [(kind: ReceiptKind, token: String)] = [
        (.rideshare, "groundTransport"),
        (.hotel, "lodging"),
        (.airline, "airfare"),
        (.restaurant, "meals"),
        (.businessService, "businessServices"),
        (.unknown, "unknownCategory"),
    ]

    for testCase in cases {
        let result = ReceiptImportResult(
            fileURL: URL(fileURLWithPath: ""),
            kind: testCase.kind,
            vendor: "Vendor",
            date: "2026-03-19",
            time: "08:40",
            total: Decimal(string: "20.95")
        )

        #expect(
            ReceiptRenamePlan.filename(
                for: result,
                originalExtension: "pdf",
                contentHash: "a1b2c3d4"
            )
                == "receipt_\(testCase.token)_Vendor_20260319T0840_a1b2c3d4.pdf"
        )
    }
}

@Test func planPreservesSourceFileExtension() throws {
    let directoryURL = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directoryURL) }

    let sourceURL = directoryURL.appendingPathComponent("source.heic")
    try "receipt".write(to: sourceURL, atomically: true, encoding: .utf8)
    let result = ReceiptImportResult(
        fileURL: sourceURL,
        kind: .restaurant,
        vendor: "Brickhouse Cafe & Bar",
        date: "2026-06-19",
        time: "18:23",
        total: Decimal(string: "68.66")
    )

    let plan = try ReceiptRenamePlan.plan(sourceURL: sourceURL, result: result)

    #expect(
        plan.targetURL.lastPathComponent.hasPrefix(
            "receipt_meals_BrickhouseCafeBar_20260619T1823_"))
    #expect(plan.targetURL.pathExtension == "heic")
}

@Test func shortContentHashIsStableForFileContents() throws {
    let directoryURL = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directoryURL) }

    let firstURL = directoryURL.appendingPathComponent("first.txt")
    let secondURL = directoryURL.appendingPathComponent("second.txt")
    try "receipt".write(to: firstURL, atomically: true, encoding: .utf8)
    try "receipt".write(to: secondURL, atomically: true, encoding: .utf8)

    let firstHash = try ReceiptRenamePlan.shortContentHash(for: firstURL)
    let secondHash = try ReceiptRenamePlan.shortContentHash(for: secondURL)

    #expect(firstHash.count == 8)
    #expect(firstHash == secondHash)
}

@Test func detectsBatchCollisionsByTargetURL() {
    let target = URL(fileURLWithPath: "/tmp/receipt_meals_Test_20260619T1823.jpeg")
    let plans = [
        PlannedReceiptRename(sourceURL: URL(fileURLWithPath: "/tmp/a.jpeg"), targetURL: target),
        PlannedReceiptRename(sourceURL: URL(fileURLWithPath: "/tmp/b.jpeg"), targetURL: target),
    ]

    #expect(ReceiptRenamePlan.batchCollisions(in: plans).count == 1)
}

@Test func unchangedPlansAreNotBatchCollisions() {
    let first = URL(fileURLWithPath: "/tmp/a.jpeg")
    let second = URL(fileURLWithPath: "/tmp/b.jpeg")

    let plans = [
        PlannedReceiptRename(sourceURL: first, targetURL: first),
        PlannedReceiptRename(sourceURL: second, targetURL: second),
    ]

    #expect(ReceiptRenamePlan.batchCollisions(in: plans).isEmpty)
}

@Test func detectsFilesystemCollisions() throws {
    let directoryURL = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directoryURL) }

    let sourceURL = directoryURL.appendingPathComponent("source.jpeg")
    let targetURL = directoryURL.appendingPathComponent("target.jpeg")
    try "source".write(to: sourceURL, atomically: true, encoding: .utf8)
    try "target".write(to: targetURL, atomically: true, encoding: .utf8)

    let plans = [
        PlannedReceiptRename(sourceURL: sourceURL, targetURL: targetURL)
    ]

    #expect(ReceiptRenamePlan.filesystemCollisions(in: plans) == plans)
}

@Test func receiptRenamerMovesFiles() throws {
    let directoryURL = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directoryURL) }

    let sourceURL = directoryURL.appendingPathComponent("source.jpeg")
    let targetURL = directoryURL.appendingPathComponent("target.jpeg")
    try "receipt".write(to: sourceURL, atomically: true, encoding: .utf8)

    let plan = PlannedReceiptRename(sourceURL: sourceURL, targetURL: targetURL)
    try ReceiptRenamer.move(plan)

    #expect(!FileManager.default.fileExists(atPath: sourceURL.path))
    #expect(FileManager.default.fileExists(atPath: targetURL.path))
    #expect(try String(contentsOf: targetURL, encoding: .utf8) == "receipt")
}

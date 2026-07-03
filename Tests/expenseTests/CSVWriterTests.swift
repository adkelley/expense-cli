import Foundation
import Testing

@testable import ExpenseCLI
@testable import ExpenseOCR

private let testReceiptURL = URL(fileURLWithPath: "receipt.pdf")

@Test func formatsCSVRows() {
    let result = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .hotel,
        vendor: "Hilton",
        date: "2026-06-18",
        time: "20:56",
        total: Decimal(string: "522.02")
    )
    let row = ImportRow(file: "hilton.pdf", result: result)

    #expect(
        CSVWriter.csvLine(for: row)
            == "2026-06-18 20:56,Hilton,Hilton lodging,lodging,USD,522.02,522.02,hilton.pdf,ok,"
    )
}

@Test func formatsMissingTotalCSVRows() {
    let result = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .hotel,
        vendor: "Hilton",
        date: "2026-06-18",
        time: "20:56",
        total: nil
    )
    let row = ImportRow(file: "hilton.pdf", result: result)

    #expect(
        CSVWriter.csvLine(for: row)
            == "2026-06-18 20:56,Hilton,Hilton lodging,lodging,USD,,,hilton.pdf,missing_total,"
    )
}

@Test func formatsErrorCSVRows() {
    let row = ImportRow(file: "bad.pdf", error: "Unable to read receipt")

    #expect(
        CSVWriter.csvLine(for: row)
            == ",,uncategorized,uncategorized,USD,,,,error,Unable to read receipt")
}

@Test func escapesCSVFields() {
    #expect(CSVWriter.csvEscape("plain") == "plain")
    #expect(CSVWriter.csvEscape("a,b") == "\"a,b\"")
    #expect(CSVWriter.csvEscape("a\"b") == "\"a\"\"b\"")
    #expect(CSVWriter.csvEscape("a\nb") == "\"a\nb\"")
}

@Test func writesCSVHeaderForNewFilesAndAppendsRows() throws {
    let directoryURL = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    defer {
        try? FileManager.default.removeItem(at: directoryURL)
    }

    let outputURL = directoryURL.appendingPathComponent("expenses.csv")
    let firstResult = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .hotel,
        vendor: "Hilton",
        date: "2026-06-18",
        time: "20:56",
        total: Decimal(string: "522.02")
    )
    let secondResult = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .rideshare,
        vendor: "Waymo",
        date: "2026-04-15",
        time: "13:50",
        total: Decimal(string: "11.60")
    )

    try CSVWriter.write(
        rows: [
            ImportRow(file: "hilton.pdf", result: firstResult),
            ImportRow(file: "waymo.pdf", result: secondResult),
        ], to: outputURL)

    let csv = try String(contentsOf: outputURL, encoding: .utf8)
    #expect(
        csv
            == """
            Timestamp,Merchant,Description,Category,Currency,Amount,USD Total,Receipt,Status,Error
            2026-04-15 13:50,Waymo,Waymo ride,ground transport,USD,11.6,11.6,waymo.pdf,ok,
            2026-06-18 20:56,Hilton,Hilton lodging,lodging,USD,522.02,522.02,hilton.pdf,ok,

            """)
}

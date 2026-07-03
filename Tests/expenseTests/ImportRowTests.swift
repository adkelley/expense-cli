import Foundation
import Testing

@testable import ExpenseCLI
@testable import ExpenseOCR

private let testReceiptURL = URL(fileURLWithPath: "receipt.pdf")

@Test func importRowStatusReflectsResultState() {
    let completeResult = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .hotel,
        vendor: "Hilton",
        date: "2026-06-18",
        time: "20:56",
        total: Decimal(string: "522.02")
    )
    let missingTotalResult = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .hotel,
        vendor: "Hilton",
        date: "2026-06-18",
        time: "20:56",
        total: nil
    )

    #expect(ImportRow(file: "hilton.pdf", result: completeResult).status == "ok")
    #expect(ImportRow(file: "hilton.pdf", result: missingTotalResult).status == "missing_total")
    #expect(ImportRow(file: "hilton.pdf", error: "bad pdf").status == "error")
}

@Test func importRowCopiesTimeFromResult() {
    let result = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .hotel,
        vendor: "Hilton",
        date: "2026-06-18",
        time: "8:56 PM",
        total: Decimal(string: "522.02")
    )

    #expect(ImportRow(file: "hilton.pdf", result: result).time == "8:56 PM")
}

@Test func importRowKeepsSourcePathAndLocalReceiptURL() {
    let result = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .hotel,
        vendor: "Hilton",
        date: "2026-06-18",
        time: "8:56 PM",
        total: Decimal(string: "522.02")
    )
    let row = ImportRow(file: "hilton.pdf", result: result)

    #expect(row.sourcePath == "hilton.pdf")
    #expect(row.receiptURL == "hilton.pdf")
}

@Test func leavesUSDTotalBlankForNonUSDCurrencyRows() {
    let result = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .restaurant,
        vendor: "GRANSTA TOKYO",
        date: "2022-05-29",
        time: "09:20",
        currency: "JPY",
        total: Decimal(370)
    )
    let row = ImportRow(file: "tokyo.pdf", result: result)

    #expect(
        CSVWriter.csvLine(for: row)
            == "2022-05-29 09:20,GRANSTA TOKYO,GRANSTA TOKYO meal,meals,JPY,370,,tokyo.pdf,ok,"
    )
}

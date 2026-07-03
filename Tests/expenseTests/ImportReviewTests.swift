import ExpenseCLI
import ExpenseOCR
import Foundation
import Testing

private let testReceiptURL = URL(fileURLWithPath: "receipt.pdf")

@Test func importReviewIncludesRowsWithMissingTotalsAndErrors() {
    let okResult = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .restaurant,
        vendor: "Brickhouse Cafe & Bar",
        date: "2026-06-19",
        time: "18:23",
        total: Decimal(string: "68.66")
    )
    let missingTotalResult = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .hotel,
        vendor: "Hilton",
        date: "2026-06-18",
        time: "20:56",
        total: nil
    )

    let okRow = ImportRow(file: "/tmp/brickhouse.jpeg", result: okResult)
    let missingTotalRow = ImportRow(file: "/tmp/hilton.pdf", result: missingTotalResult)
    let errorRow = ImportRow(file: "/tmp/bad.pdf", error: "Unable to read receipt")

    #expect(
        ImportReview.rowsNeedingReview(from: [okRow, missingTotalRow, errorRow])
            .map(\.sourcePath)
            == ["/tmp/hilton.pdf", "/tmp/bad.pdf"]
    )
}

@Test func importReviewSummaryUsesBasenameAndIncludesErrorDetails() {
    let missingTotalResult = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .hotel,
        vendor: "Hilton",
        date: "2026-06-18",
        time: "20:56",
        total: nil
    )
    let missingTotalRow = ImportRow(file: "/tmp/hilton.pdf", result: missingTotalResult)
    let errorRow = ImportRow(file: "/tmp/bad.pdf", error: "Unable to read receipt")

    #expect(
        ImportReview.summaryLines(for: [missingTotalRow, errorRow])
            == [
                "  missing_total: hilton.pdf",
                "  error: bad.pdf - Unable to read receipt",
            ]
    )
}

@Test func importReviewSummaryIsEmptyWhenAllRowsAreOk() {
    let result = ReceiptImportResult(
        fileURL: testReceiptURL,
        kind: .restaurant,
        vendor: "Brickhouse Cafe & Bar",
        date: "2026-06-19",
        time: "18:23",
        total: Decimal(string: "68.66")
    )

    #expect(ImportReview.summaryLines(for: [ImportRow(file: "/tmp/brickhouse.jpeg", result: result)]).isEmpty)
}

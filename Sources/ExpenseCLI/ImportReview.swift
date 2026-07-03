import Foundation

public enum ImportReview {
    public static func rowsNeedingReview(from rows: [ImportRow]) -> [ImportRow] {
        rows.filter { $0.status != "ok" }
    }

    public static func summaryLines(for rows: [ImportRow]) -> [String] {
        rowsNeedingReview(from: rows).map(summaryLine)
    }

    private static func summaryLine(for row: ImportRow) -> String {
        let filename = URL(fileURLWithPath: row.sourcePath).lastPathComponent

        if let error = row.error {
            return "  \(row.status): \(filename) - \(error)"
        }

        return "  \(row.status): \(filename)"
    }
}

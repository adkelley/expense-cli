import Foundation

public enum CSVWriter {
    public static func write(rows: [ImportRow], to outputURL: URL) throws {
        let fileExists = FileManager.default.fileExists(atPath: outputURL.path)

        if !fileExists {
            try appendCSVLine(
                "Timestamp,Merchant,Description,Category,Currency,Amount,USD Total,Receipt,Status,Error",
                to: outputURL)
        }

        let sortedRows = rows.sorted { lhs, rhs in
            switch (timestamp(for: lhs), timestamp(for: rhs)) {
            case (let left?, let right?):
                if left == right { return lhs.sourcePath < rhs.sourcePath }
                return left < right
            case (nil, _?):
                return false
            case (_?, nil):
                return true
            case (nil, nil):
                return lhs.sourcePath < rhs.sourcePath
            }

        }
        for row in sortedRows {
            try appendCSVLine(csvLine(for: row), to: outputURL)
        }
    }

    public static func appendCSVLine(_ line: String, to outputURL: URL) throws {
        let text = line + "\n"
        if FileManager.default.fileExists(atPath: outputURL.path) {
            let handle = try FileHandle(forWritingTo: outputURL)
            try handle.seekToEnd()
            if let data = text.data(using: .utf8) {
                try handle.write(contentsOf: data)
            }
            try handle.close()
        } else {
            try text.write(to: outputURL, atomically: true, encoding: .utf8)
        }
    }

    public static func csvLine(for row: ImportRow) -> String {
        let currency = row.currency?.uppercased() ?? "USD"
        let amount = row.total.map { "\($0)" } ?? ""
        let usdTotal = currency == "USD" ? amount : ""
        let fields = [
            timestamp(for: row) ?? "",
            row.vendor ?? "",
            row.description,
            row.catagory,
            currency,
            amount,
            usdTotal,
            row.receiptURL ?? "",
            row.status,
            row.error ?? "",
        ]

        return fields.map(csvEscape).joined(separator: ",")
    }

    public static func timestamp(for row: ImportRow) -> String? {
        guard let date = row.date else {
            return nil
        }

        guard let time = row.time else {
            return date
        }

        return "\(date) \(time)"
    }

    public static func csvEscape(_ field: String) -> String {
        guard
            field.contains(",")
                || field.contains("\"")
                || field.contains("\n")
        else {
            return field
        }

        return "\"\(field.replacingOccurrences(of: "\"", with: "\"\""))\""
    }
}

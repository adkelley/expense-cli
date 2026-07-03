import Foundation

extension ReceiptOCR {
    public static func extractAirlineTotal(from lines: [RecognizedReceiptLine]) -> MoneyAmount? {
        let paymentLines = [
            "total",
            "total air cost",
        ]
        for line in lines {
            let lowercased = line.text.lowercased()
            guard paymentLines.contains(where: { lowercased.contains($0) }) else { continue }
            if let amount = extractMoneyAmount(from: line.text) {
                return amount
            }
        }

        return nil
    }

    public static func extractAirlineVendor(from lines: [RecognizedReceiptLine]) -> String? {
        let text = lines.map(\.text).joined(separator: "\n").lowercased()
        let vendors = [
            ("united airlines", "United Airlines"),
            ("united express", "United Airlines"),
            ("southwest airlines", "Southwest Airlines"),
        ]
        return vendors.first { keyword, _ in
            text.contains(keyword)
        }?.1
    }
}

import Foundation

extension ReceiptOCR {
    public static func extractBusinessServiceTotal(from lines: [RecognizedReceiptLine])
        -> MoneyAmount?
    {
        for index in lines.indices.reversed() {
            let text = lines[index].text.lowercased()

            guard text.contains("total")
            else {
                continue
            }

            let window = lines[index...].prefix(6)
            let amounts = window.compactMap { line in
                extractMoneyAmount(from: line.text)
            }

            if let best = amounts.last(where: { $0.amount > 0 }) {
                return best
            }
        }
        return nil
    }

    public static func extractBusinessServiceVendor(from lines: [RecognizedReceiptLine]) -> String?
    {
        let normalizedText =
            lines
            .map(\.text)
            .joined(separator: " ")
            .lowercased()
            .replacingOccurrences(of: ".", with: "")
        let vendors = [
            ("fedex office", "FedEx Office"),
            ("ups store", "UPS Store"),
            ("staples", "Staples"),
        ]
        return vendors.first { keyword, _ in
            normalizedText.contains(keyword)
        }?.1
    }
}

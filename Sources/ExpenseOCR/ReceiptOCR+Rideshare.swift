import Foundation

extension ReceiptOCR {
    public static func extractRideshareTotal(from lines: [RecognizedReceiptLine]) -> MoneyAmount? {
        let paymentTerms = [
            "apple pay",
            "american express",
            "visa",
            "mastercard",
            "discover",
            "paypal",
            "payments",
            "trip total",  // waymo
        ]

        for line in lines {
            let lowercased = line.text.lowercased()

            guard paymentTerms.contains(where: { lowercased.contains($0) }) else { continue }

            if let amount = extractMoneyAmount(from: line.text) {
                return amount
            }
        }

        return nil

    }

    public static func extractRideshareVendor(from lines: [RecognizedReceiptLine]) -> String? {
        let text = lines.map(\.text).joined(separator: "\n").lowercased()
        let vendors = [
            ("uber", "Uber"),
            ("lyft", "Lyft"),
            ("zoox", "Zoox"),
            ("waymo", "Waymo"),
        ]
        return vendors.first { keyword, _ in
            text.contains(keyword)
        }?.1
    }
}

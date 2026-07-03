import Foundation

extension ReceiptOCR {
    public static func extractHotelTotal(from lines: [RecognizedReceiptLine]) -> MoneyAmount? {
        let explicitTotalLabels = [
            "total for room",
            "total cost",
            "amount paid",
            "grand total",
        ]

        for line in lines {
            let lowercased = line.text.lowercased()
            guard
                explicitTotalLabels.contains(where: { lowercased.contains($0) })
                    || lowercased.hasPrefix("total:")
                    || lowercased.hasPrefix("total ")
            else { continue }

            if let amount = extractMoneyAmount(from: line.text) {
                return amount
            }
        }

        if let folioTotal = extractHotelFolioChargeTotal(from: lines) {
            return folioTotal
        }

        return nil
    }

    static func extractHotelFolioChargeTotal(from lines: [RecognizedReceiptLine]) -> MoneyAmount? {
        let chargeTerms = [
            "room charge",
            "room tax",
            "resort charge",
            "rental",
        ]
        let ignoredTerms = [
            "balance",
            "credit",
            "dep transfr",
            "deposit",
            "payment",
            "transfer",
            "xfr",
        ]

        let charges = lines.compactMap { line -> MoneyAmount? in
            let lowercased = line.text.lowercased()

            guard chargeTerms.contains(where: { lowercased.contains($0) }) else {
                return nil
            }

            guard !ignoredTerms.contains(where: { lowercased.contains($0) }) else {
                return nil
            }

            return extractMoneyAmount(from: line.text)
        }

        let total = charges.map(\.amount).reduce(Decimal(0), +)
        return total > 0 ? MoneyAmount(amount: total, currency: nil) : nil
    }

    public static func extractHotelVendor(from lines: [RecognizedReceiptLine]) -> String? {
        let text = lines.map(\.text).joined(separator: "\n").lowercased()
        let vendors = [
            ("expedia", "Expedia"),
            ("embassy suites", "Embassy Suites"),
            ("farmers daughter", "Farmers Daughter"),
            ("hilton", "Hilton"),
        ]
        return vendors.first { keyword, _ in
            text.contains(keyword)
        }?.1
    }
}

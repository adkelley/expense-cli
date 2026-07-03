import Foundation

public struct MoneyAmount: Equatable {
    public let amount: Decimal
    public let currency: String?
}

extension ReceiptOCR {
    /// Extracts a money amount from a single OCR text line.
    ///
    /// - Parameter text: A single recognized OCR line.
    /// - Returns: A decimal amount if the line contains a money-like value; otherwise `nil`.
    public static func extractMoneyAmount(from text: String) -> MoneyAmount? {
        let currency = extractCurrency(from: text)
        let patterns = [
            #"[$€£]\s*\d+[\.\,]\d{2}"#,
            #"\d+[\.\,]\d{2}\s*(USD|EUR|GBP|CAD|AUD)"#,
            #"([¥￥]|JPY)\s*(\d{1,3}(,\d{3})+|\d+)(\.\d{2})?"#,
            #"(\d{1,3}(,\d{3})+|\d+)(\.\d{2})?\s*JPY"#,
            #"\d+[\.\,]\d{2}"#,
        ]

        guard
            let match = patterns.lazy.compactMap({ pattern -> Substring? in
                guard let regex = try? Regex(pattern),
                    let match = text.firstMatch(of: regex)
                else { return nil }

                return text[match.range]
            }).first
        else {
            return nil
        }

        let amountText = String(match)
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: "€", with: "")
            .replacingOccurrences(of: "¥", with: "")
            .replacingOccurrences(of: "￥", with: "")
            .replacingOccurrences(of: "£", with: "")
            .replacingOccurrences(of: "USD", with: "")
            .replacingOccurrences(of: "EUR", with: "")
            .replacingOccurrences(of: "JPY", with: "")
            .replacingOccurrences(of: "GBP", with: "")
            .replacingOccurrences(of: "CAD", with: "")
            .replacingOccurrences(of: "AUD", with: "")
            .replacingOccurrences(of: " ", with: "")

        let normalizedAmountText =
            currency == "JPY"
            ? amountText.replacingOccurrences(of: ",", with: "")
            : amountText.replacingOccurrences(of: ",", with: ".")

        guard let amount = Decimal(string: normalizedAmountText) else {
            return nil
        }

        return MoneyAmount(amount: amount, currency: currency)
    }

    public static func extractCurrency(from text: String) -> String? {
        let uppercased = text.uppercased()
        let currencyCodes = ["USD", "EUR", "JPY", "GBP", "CAD", "AUD"]

        if let code = currencyCodes.first(where: { uppercased.contains($0) }) {
            return code
        }

        if text.contains("$") {
            return "USD"
        }

        if text.contains("€") {
            return "EUR"
        }

        if text.contains("¥") || text.contains("￥") {
            return "JPY"
        }

        if text.contains("£") {
            return "GBP"
        }

        return nil
    }
}

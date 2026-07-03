import Foundation

extension ReceiptOCR {
    public static func extractRestaurantTotal(from lines: [RecognizedReceiptLine]) -> MoneyAmount? {
        if let japaneseTotal = extractJapaneseReceiptTotal(from: lines) {
            return japaneseTotal
        }

        for index in lines.indices.reversed() {
            let text = lines[index].text.lowercased()

            guard text.contains("total") || text.contains("tota")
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

    static func extractJapaneseReceiptTotal(from lines: [RecognizedReceiptLine]) -> MoneyAmount? {
        let totalTerms = ["合計", "合お", "合計額", "お会計"]

        for index in lines.indices {
            guard totalTerms.contains(where: { lines[index].text.contains($0) }) else {
                continue
            }

            let window = lines[index...].prefix(10)
            let amounts = window.compactMap { line in
                extractMoneyAmount(from: line.text) ?? extractJapaneseBareYenAmount(from: line.text)
            }

            if let best = amounts.first(where: { $0.amount > 0 }) {
                return best
            }
        }

        return nil
    }

    static func extractJapaneseBareYenAmount(from text: String) -> MoneyAmount? {
        let pattern = #"[·･・]\s*(\d{1,3}(,\d{3})*|\d+)"#

        guard let regex = try? Regex(pattern),
            let match = text.firstMatch(of: regex)
        else {
            return nil
        }

        let amountText = String(text[match.range])
            .replacingOccurrences(of: "·", with: "")
            .replacingOccurrences(of: "･", with: "")
            .replacingOccurrences(of: "・", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ",", with: "")

        guard let amount = Decimal(string: amountText) else {
            return nil
        }

        return MoneyAmount(amount: amount, currency: "JPY")
    }

    public static func extractRestaurantVendor(from lines: [RecognizedReceiptLine]) -> String? {
        var candidates = [(text: String, score: Double)]()
        let businessTerms = ["cafe", "bar", "market", "restaurant"]
        let addressTerms = [
            " st", " street",
            " ave", " avenue",
            " rd", " road",
            " blvd", " boulevard",
            " dr", " drive",
            " pky", " parkway",
        ]
        let rejectedWords = [
            "server", "check", "guest", "order", "ordered",
            "table", "transaction", "credit", "sale", "account",
            "amex", "visa", "instore", "in store", "dine in",
            "dine-in", "cashier", "takeout", "take out", "to go",
            "pickup", "delivery",
        ]
        let locationTerms = [
            "san francisco"
        ]

        let websiteTerms =
            ["www.", ".com", ".net", ".org", "http://", "https://"]

        let firstFewLines = 10
        for (offset, line) in lines.prefix(firstFewLines).enumerated() {
            let text = line.text.trimmingCharacters(in: .whitespacesAndNewlines)

            guard !text.isEmpty else {
                continue
            }

            guard text.contains(where: { $0.isLetter }) else {
                continue
            }

            guard extractDate(from: text) == nil else {
                continue
            }

            guard !containsTime(text) else {
                continue
            }

            guard extractMoneyAmount(from: text) == nil else {
                continue
            }

            let lowercased = text.lowercased()

            guard !rejectedWords.contains(where: { lowercased.contains($0) }) else {
                continue
            }

            guard !websiteTerms.contains(where: { lowercased.contains($0) }) else {
                continue
            }

            // Skip lines that are likely email addresses or social media handles
            guard !text.hasPrefix("@") else {
                continue
            }

            guard !lowercased.contains("@") else {
                continue
            }

            // Skip address like lines
            let startsWithNumber = text.first?.isNumber == true

            let looksLikeAddress =
                startsWithNumber && addressTerms.contains(where: { lowercased.contains($0) })

            guard !looksLikeAddress else {
                continue
            }

            guard !looksLikeStateZip(text) else {
                continue
            }

            var score = Double(line.confidence) * 2.0
            // Boost if the vendor name candidate is from the first few lines
            score += Double(firstFewLines - offset) * 0.15

            let words = text.split(separator: " ")
            if words.count >= 2 {
                score += 1.0
            }

            if businessTerms.contains(where: { lowercased.contains($0) }) {
                score += 2.0
            }

            if text.contains("&") {
                score += 0.5
            }

            // city lines often end with a comma, so penalize them
            if text.hasSuffix(",") {
                score -= 2.0
            }

            if startsWithNumber {
                score -= 3.0
            }

            if words.count == 1 && text == text.uppercased() {
                score -= 1.0
            }

            let startsWithLocation = locationTerms.contains(where: { lowercased.hasPrefix($0) })
            if startsWithLocation {
                score -= 2.0
            }

            if score > 0.0 {
                candidates.append((text: text, score: score))
            }
        }

        if candidates.isEmpty {
            return nil
        }

        let sorted = candidates.sorted(by: { $0.score > $1.score })
        return sorted.first?.text
    }

    public static func looksLikeStateZip(_ text: String) -> Bool {
        let pattern = #"\b[A-Za-z]{2}\s+\d{5}(-\d{4})?\b"#

        guard let regex = try? Regex(pattern) else {
            return false
        }

        return text.firstMatch(of: regex) != nil
    }

    public static func containsTime(_ text: String) -> Bool {
        let pattern = #"\b\d{1,2}:\d{2}(:\d{2})?\s*([AP]M)?\b"#

        guard let regex = try? Regex(pattern) else {
            return false
        }

        return text.firstMatch(of: regex) != nil
    }
}

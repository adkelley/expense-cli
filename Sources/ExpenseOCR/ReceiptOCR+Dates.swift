import Foundation

extension ReceiptOCR {
    public static func extractDate(from lines: [RecognizedReceiptLine]) -> String? {
        for line in lines {
            if let date = extractDate(from: line.text) {
                return date
            }
        }
        return nil
    }

    public static func extractDate(from text: String) -> String? {
        if let date = extractNumericDate(from: text) {
            return date
        }

        if let date = extractJapaneseDate(from: text) {
            return date
        }

        if let date = extractYearFirstDate(from: text) {
            return date
        }

        if let date = extractMonthNameDate(from: text) {
            return date
        }

        return nil
    }

    static func extractJapaneseDate(from text: String) -> String? {
        let pattern = #"(\d{4})年(\d{1,2})月(\d{1,2})日"#

        guard let regex = try? Regex(pattern),
            let match = text.firstMatch(of: regex)
        else {
            return nil
        }

        let matchedText = String(text[match.range])
        let parts = matchedText.split { character in
            character == "年" || character == "月" || character == "日"
        }

        guard parts.count == 3,
            let year = Int(parts[0]),
            let month = Int(parts[1]),
            let day = Int(parts[2])
        else {
            return nil
        }

        guard (1...12).contains(month),
            (1...31).contains(day)
        else {
            return nil
        }

        return String(format: "%04d-%02d-%02d", year, month, day)
    }

    static func extractYearFirstDate(from text: String) -> String? {
        let pattern = #"\b(\d{4})[/-](\d{1,2})[/-](\d{1,2})(?=\b|[（(]|\s|\d{1,2}:\d{2})"#

        guard let regex = try? Regex(pattern),
            let match = text.firstMatch(of: regex)
        else {
            return nil
        }

        let parts = String(text[match.range]).split { character in
            character == "/" || character == "-"
        }

        guard parts.count == 3,
            let year = Int(parts[0]),
            let month = Int(parts[1]),
            let day = Int(parts[2])
        else {
            return nil
        }

        guard (1...12).contains(month),
            (1...31).contains(day)
        else {
            return nil
        }

        return String(format: "%04d-%02d-%02d", year, month, day)
    }

    public static func extractMonthNameDate(from text: String) -> String? {
        let pattern =
            #"\b([A-Za-z]{3,9})\.?\s+(\d{1,2}),?\s+(\d{2,4})(?=\b|\s*\d{1,2}:\d{2}\s*[AP]M\b)"#

        guard let regex = try? Regex(pattern),
            let match = text.firstMatch(of: regex)
        else {
            return nil
        }

        let matchedText = String(text[match.range])
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: ",", with: "")

        let parts = matchedText.split { character in
            character == " "
        }

        guard parts.count == 3,
            let day = Int(parts[1]),
            let rawYear = Int(parts[2])
        else {
            return nil
        }

        let monthName = parts[0].lowercased()

        let months = [
            "jan": 1, "january": 1,
            "feb": 2, "february": 2,
            "mar": 3, "march": 3,
            "apr": 4, "april": 4,
            "may": 5,
            "jun": 6, "june": 6,
            "jul": 7, "july": 7,
            "aug": 8, "august": 8,
            "sep": 9, "sept": 9, "september": 9,
            "oct": 10, "october": 10,
            "nov": 11, "november": 11,
            "dec": 12, "december": 12,
        ]

        guard let month = months[String(monthName)] else {
            return nil
        }

        let year = rawYear < 100 ? 2000 + rawYear : rawYear

        guard (1...31).contains(day) else {
            return nil
        }

        return String(format: "%04d-%02d-%02d", year, month, day)

    }

    static func extractNumericDate(from text: String) -> String? {
        let pattern = #"\b(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})(?=\b|\s*\d{1,2}:\d{2}\s*[AP]M\b)"#

        guard let regex = try? Regex(pattern),
            let match = text.firstMatch(of: regex)
        else {
            return nil
        }

        let parts = String(text[match.range]).split { character in
            character == "/" || character == "-"
        }

        guard parts.count == 3,
            let month = Int(parts[0]),
            let day = Int(parts[1]),
            let rawYear = Int(parts[2])
        else {
            return nil
        }

        let year = rawYear < 100 ? 2000 + rawYear : rawYear

        guard (1...12).contains(month),
            (1...31).contains(day)
        else {
            return nil
        }

        return String(format: "%04d-%02d-%02d", year, month, day)
    }
}

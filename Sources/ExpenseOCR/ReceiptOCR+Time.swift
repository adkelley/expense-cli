import Foundation

extension ReceiptOCR {
    public static func extractTime(from lines: [RecognizedReceiptLine]) -> String? {
        for line in lines {
            if let time = extractTime(from: line.text) {
                return time
            }
        }
        return nil
    }

    public static func extractTime(from text: String) -> String? {
        let pattern = #"\b(\d{1,6}):(\d{2})\s*([AaPp][Mm])?\b"#

        guard let regex = try? Regex(pattern),
            let match = text.firstMatch(of: regex)
        else {
            return nil
        }

        let parts = String(text[match.range]).split { character in
            character == ":" || character == " "
        }

        guard parts.count >= 2,
            let hour = parseHour(from: parts[0]),
            let (minutes, minuteAmPm) = parseMinutesAndAmPm(from: parts[1])
        else {
            return nil
        }

        let amPm = parts.count >= 3 ? String(parts[2]).uppercased() : minuteAmPm

        guard minutes >= 0, minutes <= 59 else {
            return nil
        }

        if let amPm {
            guard hour >= 1, hour <= 12 else {
                return nil
            }

            let normalizedHour =
                amPm == "PM" && hour != 12 ? hour + 12 : amPm == "AM" && hour == 12 ? 0 : hour

            return String(format: "%02d:%02d", normalizedHour, minutes)
        }

        guard hour >= 0, hour <= 23 else {
            return nil
        }

        return String(format: "%02d:%02d", hour, minutes)
    }

    private static func parseHour(from text: Substring) -> Int? {
        if text.count <= 2 {
            return Int(text)
        }

        guard text.count == 5 || text.count == 6 else {
            return nil
        }

        let yearEnd = text.index(text.startIndex, offsetBy: 4)
        guard Int(text[..<yearEnd]) != nil else {
            return nil
        }

        return Int(text[yearEnd...])
    }

    private static func parseMinutesAndAmPm(from text: Substring) -> (Int, String?)? {
        let minuteText = text.prefix(2)
        guard minuteText.count == 2,
            let minutes = Int(minuteText)
        else {
            return nil
        }

        let suffix = text.dropFirst(2)
        if suffix.isEmpty {
            return (minutes, nil)
        }

        let amPm = String(suffix).uppercased()
        guard amPm == "AM" || amPm == "PM" else {
            return nil
        }

        return (minutes, amPm)
    }
}

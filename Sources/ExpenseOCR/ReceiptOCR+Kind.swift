extension ReceiptOCR {
    public static func extractKind(from lines: [RecognizedReceiptLine]) -> ReceiptKind {
        let text = lines.map(\.text).joined(separator: "\n").lowercased()

        // Airline
        if text.contains("united airlines")
            || text.contains("southwest airlines")
        {
            return .airline
        }

        // Rideshare
        if text.contains("uber") || text.contains("lyft")
            || text.contains("waymo")
        {
            return .rideshare
        }

        // Hotel
        if text.contains("embassy suites")
            || text.contains("farmers daughter")
            || text.contains("expedia")
            || text.contains("hilton")
        {
            return .hotel
        }

        // Business Service
        if text.contains("fedex")
            || text.contains("ups")
            || text.contains("staples")
        {
            return .businessService
        }

        if text.contains("server")
            || text.contains("table")
            || text.contains("guest")
            || text.contains("subtotal")
            || text.contains("tip")
            || text.contains("ミニストップ")
            || text.contains("領収")
            || text.contains("合計")
            || text.contains("合お")
        {
            return .restaurant
        }

        return .unknown
    }
}

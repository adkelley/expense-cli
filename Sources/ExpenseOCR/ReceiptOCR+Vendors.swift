extension ReceiptOCR {
    /// Extracts the most likely receipt vendor from recognized OCR lines.
    public static func extractVendor(from lines: [RecognizedReceiptLine], kind: ReceiptKind)
        -> String?
    {
        switch kind {
        case .airline:
            return extractAirlineVendor(from: lines)
        case .rideshare:
            return extractRideshareVendor(from: lines)
        case .hotel:
            return extractHotelVendor(from: lines)
        case .businessService:
            return extractBusinessServiceVendor(from: lines)
        case .restaurant:
            return extractRestaurantVendor(from: lines)
        case .unknown:
            return nil
        }
    }
}

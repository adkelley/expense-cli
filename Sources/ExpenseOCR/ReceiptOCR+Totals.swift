import Foundation

extension ReceiptOCR {
    public static func extractTotal(from lines: [RecognizedReceiptLine], kind: ReceiptKind)
        -> MoneyAmount?
    {
        switch kind {
        case .rideshare:
            return extractRideshareTotal(from: lines)
        case .airline:
            return extractAirlineTotal(from: lines)
        case .hotel:
            return extractHotelTotal(from: lines)
        case .businessService:
            return extractBusinessServiceTotal(from: lines)
        case .restaurant:
            return extractRestaurantTotal(from: lines)
        case .unknown:
            return nil
        }
    }
}

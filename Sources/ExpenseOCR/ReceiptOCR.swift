import Foundation

public struct ReceiptImportResult: Codable, Equatable {
    public let fileURL: URL
    public let kind: ReceiptKind
    public let vendor: String?
    public let date: String?
    public let time: String?
    public let currency: String?
    public let total: Decimal?

    public init(
        fileURL: URL,
        kind: ReceiptKind,
        vendor: String?,
        date: String?,
        time: String?,
        currency: String? = nil,
        total: Decimal?
    ) {
        self.fileURL = fileURL
        self.kind = kind
        self.vendor = vendor
        self.date = date
        self.time = time
        self.currency = currency
        self.total = total
    }
}

public struct RecognizedReceiptLine: Equatable {
    public let text: String
    public let confidence: Float

    public init(text: String, confidence: Float) {
        self.text = text
        self.confidence = confidence
    }
}

public enum ReceiptOCR {
    public static func importReceipt(from imageURL: URL, debug: Bool = false) async throws
        -> ReceiptImportResult
    {
        let lines = try await extractReceiptLines(from: imageURL)

        if debug {
            for line in lines {
                print(line)
            }
        }

        let kind = extractKind(from: lines)
        let moneyAmount = extractTotal(from: lines, kind: kind)
        return ReceiptImportResult(
            fileURL: imageURL,
            kind: kind,
            vendor: extractVendor(from: lines, kind: kind),
            date: extractDate(from: lines),
            time: extractTime(from: lines),
            currency: moneyAmount?.currency,
            total: moneyAmount?.amount
        )
    }
}

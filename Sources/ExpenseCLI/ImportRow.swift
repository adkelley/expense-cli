import ExpenseOCR
import Foundation

public struct ImportRow {
    public let sourcePath: String
    public let receiptURL: String?
    public let vendor: String?
    public let date: String?
    public let time: String?
    public let kind: String?
    public let currency: String?
    public let total: Decimal?
    public let error: String?

    var catagory: String {
        switch kind {
        case "airline":
            return "airfare"
        case "hotel":
            return "lodging"
        case "rideshare":
            return "ground transport"
        case "restaurant":
            return "meals"
        case "businessService":
            return "business services"
        default:
            return "uncategorized"
        }
    }

    var description: String {
        guard let vendor else {
            return catagory
        }

        switch kind {
        case "airline":
            return "\(vendor) airfare"
        case "hotel":
            return "\(vendor) lodging"
        case "rideshare":
            return "\(vendor) ride"
        case "businessService":
            return "\(vendor) business service"
        case "restaurant":
            return "\(vendor) meal"
        default:
            return vendor
        }
    }

    var status: String {
        if error != nil {
            return "error"
        }

        if total == nil {
            return "missing_total"
        }

        return "ok"
    }

    public init(file: String, result: ReceiptImportResult) {
        self.sourcePath = file
        self.receiptURL = file
        self.vendor = result.vendor
        self.date = result.date
        self.time = result.time
        self.kind = result.kind.rawValue
        self.currency = result.currency
        self.total = result.total
        self.error = nil
    }

    public init(file: String, result: ReceiptImportResult, receiptURL: String) {
        self.sourcePath = file
        self.receiptURL = receiptURL
        self.vendor = result.vendor
        self.date = result.date
        self.time = result.time
        self.kind = result.kind.rawValue
        self.currency = result.currency
        self.total = result.total
        self.error = nil
    }

    public init(file: String, error: String) {
        self.sourcePath = file
        self.receiptURL = nil
        self.vendor = nil
        self.date = nil
        self.time = nil
        self.kind = nil
        self.currency = nil
        self.total = nil
        self.error = error
    }
}

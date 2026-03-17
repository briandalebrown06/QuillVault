import Foundation

/// A financial event tied to a collection item.
/// Used for total spend, sales, net profit, and ROI calculations.
struct Transaction: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var editionID: UUID?
    var filmKey: String?
    var type: TransactionType
    var amount: Double
    var retailerOrBuyer: String?
    var date: Date = Date()
    var notes: String?
    var orderID: UUID?

    // MARK: - Computed

    var isInflow: Bool { type.isInflow }

    var signedAmount: Double { isInflow ? amount : -amount }

    var formattedDate: String {
        date.formatted(.dateTime.month(.abbreviated).day().year())
    }

    var formattedAmount: String {
        String(format: "%@$%.2f", isInflow ? "+" : "-", amount)
    }
}

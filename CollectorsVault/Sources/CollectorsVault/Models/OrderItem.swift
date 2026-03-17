import Foundation

// MARK: - Order Line Item

struct OrderLineItem: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var description: String
    var price: Double
    var quantity: Int = 1
    var notes: String?
}

// MARK: - OrderItem

/// An entry in the preorder / order pipeline.
/// Tracks status, release and charge dates, and links to an owned edition
/// once delivered.
struct OrderItem: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var title: String
    var editionTitle: String?
    var retailer: String
    var orderStatus: OrderStatus = .preorder

    // Dates
    var orderDate: Date = Date()
    var releaseDate: Date?
    var estimatedChargeDate: Date?
    var deliveredDate: Date?

    // Financial
    var price: Double
    var lineItems: [OrderLineItem] = []
    var currency: String = "USD"

    // Tracking
    var orderNumber: String?
    var trackingNumber: String?
    var trackingURL: String?

    // Links
    var linkedEditionID: UUID?

    // Visuals
    var accentHex: String?
    var coverSystemImage: String = "cart.fill"
    var remotePosterPath: String?

    // Metadata
    var notes: String?
    var dateCreated: Date = Date()
    var dateModified: Date = Date()

    // MARK: - Computed

    var isActive: Bool { orderStatus.isActive }

    var isPreorder: Bool { orderStatus == .preorder }

    var releaseMonthKey: String? {
        guard let date = releaseDate else { return nil }
        let comps = Calendar.current.dateComponents([.year, .month], from: date)
        guard let y = comps.year, let m = comps.month else { return nil }
        return String(format: "%04d-%02d", y, m)
    }

    var releaseMonthDisplay: String? {
        guard let date = releaseDate else { return nil }
        return date.formatted(.dateTime.month(.wide).year())
    }

    var chargeMonthDisplay: String? {
        guard let date = estimatedChargeDate else { return nil }
        return date.formatted(.dateTime.month(.wide).year())
    }

    var daysUntilRelease: Int? {
        guard let date = releaseDate, date > Date() else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: date).day
    }

    var isReleasingSoon: Bool {
        guard let days = daysUntilRelease else { return false }
        return days <= 14
    }

    var displayTitle: String {
        if let ed = editionTitle, !ed.isEmpty { return "\(title) – \(ed)" }
        return title
    }

    var totalCost: Double {
        if lineItems.isEmpty { return price }
        return lineItems.reduce(0) { $0 + $1.price * Double($1.quantity) }
    }
}

// MARK: - Sample Data

extension OrderItem {
    static let sample = OrderItem(
        title: "Apocalypse Now",
        editionTitle: "Final Cut 4K – Limited Edition",
        retailer: "Vinegar Syndrome",
        orderStatus: .preorder,
        orderDate: Date(),
        releaseDate: Calendar.current.date(byAdding: .month, value: 2, to: Date()),
        estimatedChargeDate: Calendar.current.date(byAdding: .month, value: 2, to: Date()),
        price: 59.99,
        accentHex: "#4E342E"
    )
}

import Foundation

/// Market value metadata for a specific edition.
/// Currently manual-entry first; designed to accept future
/// automated data sources (e.g. eBay sold listings, Discogs).
struct MarketPriceStats: Codable, Hashable {
    var lastUpdated: Date = Date()
    var currency: String = "USD"
    var lowestSold: Double?
    var highestSold: Double?
    var medianSold: Double?
    var averageSold: Double?
    var sampleSize: Int = 0
    var source: String?
    var sourceURL: String?
    var notes: String?

    // MARK: - Computed

    var isStale: Bool {
        let thirtyDays: TimeInterval = 30 * 24 * 60 * 60
        return Date().timeIntervalSince(lastUpdated) > thirtyDays
    }

    var rangeText: String? {
        guard let lo = lowestSold, let hi = highestSold else { return nil }
        return String(format: "$%.2f – $%.2f", lo, hi)
    }

    var medianOrAverage: Double? {
        medianSold ?? averageSold
    }
}

// MARK: - Retailer Price Point

/// A single price snapshot from a specific retailer.
struct RetailerPricePoint: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var retailer: String
    var price: Double
    var url: String?
    var isAffiliate: Bool = false
    var isInStock: Bool = true
    var lastChecked: Date = Date()
    var notes: String?

    var isStale: Bool {
        let sevenDays: TimeInterval = 7 * 24 * 60 * 60
        return Date().timeIntervalSince(lastChecked) > sevenDays
    }
}

// MARK: - Price History Entry

/// A timestamped price data point for charting.
struct PriceHistoryEntry: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var date: Date
    var price: Double
    var source: String?
    var note: String?
}

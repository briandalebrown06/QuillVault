import Foundation

// MARK: - Dashboard Tile

struct DashboardTile: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var type: DashboardTileType
    var isPinned: Bool = true
    var sortOrder: Int = 0
}

// MARK: - Dashboard Config

struct DashboardConfig: Codable {
    var tiles: [DashboardTile] = DashboardTileType.allCases.enumerated().map {
        DashboardTile(type: $0.element, isPinned: $0.offset < 6, sortOrder: $0.offset)
    }
    var showWishlistRadar: Bool = true
    var showPriceDrops: Bool = true
    var showReleaseCalendar: Bool = true
    var showInsightCards: Bool = true
    var showRecentlyAdded: Bool = true
}

// MARK: - Report Filter / Group By

enum ReportGroupBy: String, Codable, CaseIterable, Identifiable {
    case label = "Label"
    case format = "Format"
    case year = "Year"
    case decade = "Decade"
    case month = "Month Added"
    case location = "Location"
    case priority = "Priority"
    case urgency = "Urgency"
    case oopRisk = "OOP Risk"
    case condition = "Condition"
    case editionType = "Edition Type"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

// MARK: - Report Filter

struct ReportFilter: Codable, Hashable {
    var formats: [MediaFormat] = []
    var statuses: [CollectionStatus] = []
    var editionTypes: [EditionType] = []
    var labels: [String] = []
    var tags: [String] = []
    var onlyPremiumSpecs: Bool = false
    var onlyFavorites: Bool = false
    var onlyBlindBuys: Bool = false
    var onlyUnwatched: Bool = false
    var yearMin: Int?
    var yearMax: Int?
    var priceMin: Double?
    var priceMax: Double?
    var valueMin: Double?
    var valueMax: Double?

    var isEmpty: Bool {
        formats.isEmpty && statuses.isEmpty && editionTypes.isEmpty &&
        labels.isEmpty && tags.isEmpty &&
        !onlyPremiumSpecs && !onlyFavorites && !onlyBlindBuys && !onlyUnwatched &&
        yearMin == nil && yearMax == nil &&
        priceMin == nil && priceMax == nil &&
        valueMin == nil && valueMax == nil
    }
}

// MARK: - Report Point

struct ReportPoint: Codable, Identifiable, Hashable {
    var id: String
    var label: String
    var count: Int
    var totalValue: Double
    var totalSpend: Double
}

// MARK: - Report Result

struct ReportResult: Codable, Identifiable {
    var id: UUID = UUID()
    var title: String
    var generatedAt: Date = Date()
    var groupBy: ReportGroupBy
    var filter: ReportFilter
    var points: [ReportPoint]

    var topPoint: ReportPoint? { points.max(by: { $0.count < $1.count }) }
    var totalCount: Int { points.reduce(0) { $0 + $1.count } }
    var totalValue: Double { points.reduce(0) { $0 + $1.totalValue } }
}

// MARK: - Analytics Insight

struct AnalyticsInsight: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var headline: String
    var detail: String?
    var systemImage: String = "lightbulb.fill"
    var accentHex: String = "#FFB74D"
    var generatedAt: Date = Date()
}

// MARK: - Saved Advanced Filter

struct SavedAdvancedFilter: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var filter: ReportFilter
    var sortMode: SortMode = .titleAZ
    var dateCreated: Date = Date()
}

// MARK: - Saved Analytics Report

struct SavedAnalyticsReport: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var groupBy: ReportGroupBy
    var filter: ReportFilter
    var dateCreated: Date = Date()
    var lastRun: Date?
}

// MARK: - Smart Collection Preset

struct SmartCollectionPreset: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var kind: SmartCollectionKind
    var isPinned: Bool = false
    var sortOrder: Int = 0
}

import Foundation

// MARK: - Media Format

enum MediaFormat: String, Codable, CaseIterable, Identifiable {
    case uhd4K = "4K UHD"
    case bluray = "Blu-ray"
    case dvd = "DVD"
    case vhs = "VHS"
    case laserdisc = "LaserDisc"
    case digital = "Digital"

    var id: String { rawValue }

    var displayName: String { rawValue }

    var systemImage: String {
        switch self {
        case .uhd4K: return "4.k.tv.fill"
        case .bluray: return "opticaldisc.fill"
        case .dvd: return "opticaldisc"
        case .vhs: return "videoprojector.fill"
        case .laserdisc: return "circle.dotted"
        case .digital: return "cloud.fill"
        }
    }

    var badgeColor: String {
        switch self {
        case .uhd4K: return "#4FC3F7"
        case .bluray: return "#64B5F6"
        case .dvd: return "#A5D6A7"
        case .vhs: return "#CE93D8"
        case .laserdisc: return "#FFCC02"
        case .digital: return "#90CAF9"
        }
    }
}

// MARK: - Edition Type

enum EditionType: String, Codable, CaseIterable, Identifiable {
    case standard = "Standard"
    case steelbook = "Steelbook"
    case slipcover = "Slipcover"
    case boxSet = "Box Set"
    case collectorsEdition = "Collector's Edition"
    case mediabook = "Mediabook"
    case limitedEdition = "Limited Edition"
    case criterionSpine = "Criterion"

    var id: String { rawValue }
    var displayName: String { rawValue }

    var systemImage: String {
        switch self {
        case .standard: return "rectangle.fill"
        case .steelbook: return "cylinder.fill"
        case .slipcover: return "square.2.layers.3d.bottom.filled"
        case .boxSet: return "shippingbox.fill"
        case .collectorsEdition: return "star.circle.fill"
        case .mediabook: return "book.closed.fill"
        case .limitedEdition: return "seal.fill"
        case .criterionSpine: return "c.circle.fill"
        }
    }
}

// MARK: - Collection Status

enum CollectionStatus: String, Codable, CaseIterable, Identifiable {
    case owned = "Owned"
    case wishlist = "Wishlist"
    case onOrder = "On Order"
    case sellTarget = "Sell Target"
    case traded = "Traded"
    case sold = "Sold"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

// MARK: - Open Watch Status

/// Physical state of the disc packaging
enum OpenWatchStatus: String, Codable, CaseIterable, Identifiable {
    case sealed = "Sealed"
    case openNotWatched = "Open – Not Watched"
    case openWatched = "Open – Watched"

    var id: String { rawValue }
    var displayName: String { rawValue }

    var systemImage: String {
        switch self {
        case .sealed: return "lock.fill"
        case .openNotWatched: return "lock.open"
        case .openWatched: return "checkmark.circle"
        }
    }
}

// MARK: - Watch Status

enum WatchStatus: String, Codable, CaseIterable, Identifiable {
    case unwatched = "Unwatched"
    case watchedNotThisEdition = "Watched (Other Edition)"
    case watchedThisEdition = "Watched This Edition"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

// MARK: - Condition

enum ItemCondition: String, Codable, CaseIterable, Identifiable {
    case mint = "Mint"
    case nearMint = "Near Mint"
    case veryGood = "Very Good"
    case good = "Good"
    case fair = "Fair"
    case poor = "Poor"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

// MARK: - Duplicate Disposition

enum DuplicateDisposition: String, Codable, CaseIterable, Identifiable {
    case keep = "Keep"
    case sell = "Sell"
    case trade = "Trade"
    case gift = "Gift"
    case undecided = "Undecided"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

// MARK: - Wishlist Priority

enum WishlistPriority: Int, Codable, CaseIterable, Identifiable, Comparable {
    case low = 1
    case medium = 2
    case high = 3
    case grail = 4

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        case .grail: return "Grail"
        }
    }

    var systemImage: String {
        switch self {
        case .low: return "minus.circle"
        case .medium: return "circle.fill"
        case .high: return "exclamationmark.circle.fill"
        case .grail: return "star.fill"
        }
    }

    static func < (lhs: WishlistPriority, rhs: WishlistPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

// MARK: - Purchase Urgency

enum PurchaseUrgency: Int, Codable, CaseIterable, Identifiable, Comparable {
    case noRush = 1
    case waitForSale = 2
    case buyWhenReady = 3
    case buyNow = 4
    case buyImmediately = 5

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .noRush: return "No Rush"
        case .waitForSale: return "Wait for Sale"
        case .buyWhenReady: return "Buy When Ready"
        case .buyNow: return "Buy Now"
        case .buyImmediately: return "Buy Immediately"
        }
    }

    var color: String {
        switch self {
        case .noRush: return "#9E9E9E"
        case .waitForSale: return "#64B5F6"
        case .buyWhenReady: return "#A5D6A7"
        case .buyNow: return "#FFB74D"
        case .buyImmediately: return "#EF5350"
        }
    }

    static func < (lhs: PurchaseUrgency, rhs: PurchaseUrgency) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

// MARK: - OOP Risk Level

enum OOPRiskLevel: Int, Codable, CaseIterable, Identifiable, Comparable {
    case low = 1
    case moderate = 2
    case high = 3
    case critical = 4

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .low: return "Low"
        case .moderate: return "Moderate"
        case .high: return "High"
        case .critical: return "Critical"
        }
    }

    var systemImage: String {
        switch self {
        case .low: return "checkmark.circle"
        case .moderate: return "exclamationmark.triangle"
        case .high: return "exclamationmark.triangle.fill"
        case .critical: return "flame.fill"
        }
    }

    var color: String {
        switch self {
        case .low: return "#A5D6A7"
        case .moderate: return "#FFB74D"
        case .high: return "#FF7043"
        case .critical: return "#EF5350"
        }
    }

    static func < (lhs: OOPRiskLevel, rhs: OOPRiskLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

// MARK: - Order Status

enum OrderStatus: String, Codable, CaseIterable, Identifiable {
    case preorder = "Preorder"
    case ordered = "Ordered"
    case shipped = "Shipped"
    case delivered = "Delivered"
    case cancelled = "Cancelled"
    case refunded = "Refunded"

    var id: String { rawValue }
    var displayName: String { rawValue }

    var systemImage: String {
        switch self {
        case .preorder: return "calendar.badge.clock"
        case .ordered: return "cart.fill"
        case .shipped: return "shippingbox"
        case .delivered: return "checkmark.seal.fill"
        case .cancelled: return "xmark.circle.fill"
        case .refunded: return "arrow.uturn.backward.circle.fill"
        }
    }

    var isActive: Bool {
        switch self {
        case .preorder, .ordered, .shipped: return true
        case .delivered, .cancelled, .refunded: return false
        }
    }
}

// MARK: - Watch Source Type

enum WatchSourceType: String, Codable, CaseIterable, Identifiable {
    case physicalDisc = "Physical Disc"
    case streaming = "Streaming"
    case digitalOwned = "Digital Owned"
    case rental = "Rental"
    case theater = "Theater"
    case other = "Other"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

// MARK: - Transaction Type

enum TransactionType: String, Codable, CaseIterable, Identifiable {
    case purchase = "Purchase"
    case sale = "Sale"
    case trade = "Trade"
    case refund = "Refund"
    case gift = "Gift"
    case preorderCharge = "Preorder Charge"

    var id: String { rawValue }
    var displayName: String { rawValue }

    var isInflow: Bool {
        switch self {
        case .sale, .refund: return true
        case .purchase, .trade, .gift, .preorderCharge: return false
        }
    }
}

// MARK: - Smart Collection Kind

enum SmartCollectionKind: String, Codable, CaseIterable, Identifiable {
    case blindBuysUnwatched = "Blind Buys – Unwatched"
    case upgradesNeeded = "Upgrades Needed"
    case loanedOut = "Loaned Out"
    case wishlistUnderTarget = "Wishlist Under Target"
    case duplicateCandidates = "Duplicate Candidates"
    case mostValuableUnwatched = "Most Valuable Unwatched"
    case sealedLongTerm = "Sealed Long Term"
    case premiumSpecs = "Premium Specs"
    case buyNowCandidates = "Buy Now Candidates"
    case highRiskWishlist = "High Risk Wishlist"
    case recentlyAcquired = "Recently Acquired"
    case topRated = "Top Rated"

    var id: String { rawValue }
    var displayName: String { rawValue }

    var systemImage: String {
        switch self {
        case .blindBuysUnwatched: return "questionmark.circle.fill"
        case .upgradesNeeded: return "arrow.up.circle.fill"
        case .loanedOut: return "person.2.fill"
        case .wishlistUnderTarget: return "target"
        case .duplicateCandidates: return "square.on.square.fill"
        case .mostValuableUnwatched: return "dollarsign.circle.fill"
        case .sealedLongTerm: return "lock.fill"
        case .premiumSpecs: return "sparkles"
        case .buyNowCandidates: return "cart.fill"
        case .highRiskWishlist: return "flame.fill"
        case .recentlyAcquired: return "clock.fill"
        case .topRated: return "star.fill"
        }
    }

    var description: String {
        switch self {
        case .blindBuysUnwatched: return "Bought without watching first — still untested"
        case .upgradesNeeded: return "Editions you've flagged to replace with better versions"
        case .loanedOut: return "Discs currently with someone else"
        case .wishlistUnderTarget: return "Wishlist titles at or below your target price"
        case .duplicateCandidates: return "Editions that may be redundant in your collection"
        case .mostValuableUnwatched: return "High-value titles still sealed or unwatched"
        case .sealedLongTerm: return "Sealed items held longer than 6 months"
        case .premiumSpecs: return "Dolby Vision, Atmos, DTS:X, and IMAX editions"
        case .buyNowCandidates: return "Wishlist titles recommended for immediate purchase"
        case .highRiskWishlist: return "OOP or limited wishlist titles at risk of disappearing"
        case .recentlyAcquired: return "Added in the last 30 days"
        case .topRated: return "Your highest-rated watched films"
        }
    }
}

// MARK: - Buy Recommendation

enum BuyRecommendation: String, Codable {
    case buyNow = "Buy Now"
    case waitForSale = "Wait for Sale"
    case passForNow = "Pass for Now"
    case preorder = "Preorder"
    case oop = "OOP – Buy If Found"

    var systemImage: String {
        switch self {
        case .buyNow: return "cart.fill.badge.plus"
        case .waitForSale: return "tag.circle"
        case .passForNow: return "xmark.circle"
        case .preorder: return "calendar.badge.plus"
        case .oop: return "exclamationmark.triangle.fill"
        }
    }

    var color: String {
        switch self {
        case .buyNow: return "#A5D6A7"
        case .waitForSale: return "#64B5F6"
        case .passForNow: return "#9E9E9E"
        case .preorder: return "#CE93D8"
        case .oop: return "#FF7043"
        }
    }
}

// MARK: - Region Code

enum RegionCode: String, Codable, CaseIterable, Identifiable {
    case regionA = "Region A"
    case regionB = "Region B"
    case regionC = "Region C"
    case regionFree = "Region Free"
    case region1 = "Region 1"
    case region2 = "Region 2"
    case region4 = "Region 4"
    case unknown = "Unknown"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

// MARK: - Sort Mode

enum SortMode: String, Codable, CaseIterable, Identifiable {
    case titleAZ = "Title A–Z"
    case titleZA = "Title Z–A"
    case yearNewest = "Year (Newest)"
    case yearOldest = "Year (Oldest)"
    case acquiredNewest = "Acquired (Newest)"
    case acquiredOldest = "Acquired (Oldest)"
    case priceHighLow = "Price (High–Low)"
    case valuHighLow = "Value (High–Low)"
    case label = "Label"
    case watchedFirst = "Watched First"
    case unwatchedFirst = "Unwatched First"
    case wishlistPriority = "Wishlist Priority"
    case urgency = "Urgency"
    case targetGap = "Target Gap"
    case oopRisk = "OOP Risk"
    case releaseDate = "Release Date"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

// MARK: - Dashboard Tile Type

enum DashboardTileType: String, Codable, CaseIterable, Identifiable {
    case totalOwned = "Total Owned"
    case wishlistCount = "Wishlist"
    case onOrderCount = "On Order"
    case backlogCount = "Backlog"
    case blindBuyHitRate = "Blind Buy Rate"
    case collectionValue = "Collection Value"
    case totalSpend = "Total Spend"
    case buyNowCount = "Buy Now Count"
    case preorderPressure = "Preorder Pressure"
    case overdueLoans = "Overdue Loans"
    case premiumSpecsCount = "Premium Specs"
    case averageRating = "Avg Rating"

    var id: String { rawValue }
    var displayName: String { rawValue }

    var systemImage: String {
        switch self {
        case .totalOwned: return "opticaldisc.fill"
        case .wishlistCount: return "heart.fill"
        case .onOrderCount: return "cart.fill"
        case .backlogCount: return "tray.fill"
        case .blindBuyHitRate: return "questionmark.circle.fill"
        case .collectionValue: return "dollarsign.circle.fill"
        case .totalSpend: return "creditcard.fill"
        case .buyNowCount: return "bolt.fill"
        case .preorderPressure: return "calendar.badge.exclamationmark"
        case .overdueLoans: return "exclamationmark.circle.fill"
        case .premiumSpecsCount: return "sparkles"
        case .averageRating: return "star.fill"
        }
    }
}

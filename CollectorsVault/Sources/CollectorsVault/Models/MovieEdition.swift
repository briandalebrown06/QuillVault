import Foundation

// MARK: - Disc Info

struct DiscInfo: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var discNumber: Int = 1
    var discType: String = "Blu-ray"
    var contents: String?
    var runtime: Int?
    var notes: String?
}

// MARK: - MovieEdition

/// The central model of CollectorsVault.
///
/// A MovieEdition represents a specific collectible release or wishlist target —
/// not just "a movie" but "this exact edition of this movie."
/// It carries the full collector dossier: physical identity, AV specs, financial
/// history, wishlist intelligence, loan state, storage location, and audit metadata.
struct MovieEdition: Codable, Identifiable, Hashable {

    // MARK: Identification

    var id: UUID = UUID()
    var title: String
    var originalTitle: String?
    var year: Int?
    var editionTitle: String?
    var tmdbID: Int?
    var imdbID: String?

    // MARK: Physical / Media Identity

    var format: MediaFormat = .bluray
    var editionType: EditionType = .standard
    var regionCode: RegionCode = .regionFree
    var barcode: String?
    var labelID: UUID?
    var labelName: String?        // human-readable fallback
    var studio: String?
    var discs: [DiscInfo] = []

    // MARK: Collection State

    var collectionStatus: CollectionStatus = .owned
    var openWatchStatus: OpenWatchStatus = .openNotWatched
    var watchStatus: WatchStatus = .unwatched
    var condition: ItemCondition = .mint

    // MARK: Artwork / Visuals

    /// Filename only — stored in ImageStore, NOT as raw Data.
    var localCoverImageFilename: String?
    /// TMDb poster path for remote fetch
    var remotePosterPath: String?
    var accentHex: String?
    var coverSystemImage: String = "opticaldisc.fill"

    // MARK: Collector Flags

    var isBlindBuy: Bool = false
    var isFavorite: Bool = false
    var isUpgradeCandidate: Bool = false
    var hasDamage: Bool = false
    var damageNotes: String?
    var isLimitedPressing: Bool = false

    // MARK: Media Spec Metadata

    var hasDolbyVision: Bool = false
    var hasHDR10: Bool = false
    var hasHDR10Plus: Bool = false
    var hasDolbyAtmos: Bool = false
    var hasDolbyAudio: Bool = false
    var hasDTSX: Bool = false
    var hasIMAXScenes: Bool = false
    var hasIMAXEnhanced: Bool = false
    var videoNotes: String?
    var audioNotes: String?
    var cutName: String?
    var hasCommentary: Bool = false
    var commentaryDetails: String?
    var specialFeatures: String?

    // MARK: Financial / Price Tracking

    var purchasePrice: Double?
    var pricePaidHistory: [PriceHistoryEntry] = []
    var lowestKnownPrice: Double?
    var estimatedValue: Double?
    var marketStats: MarketPriceStats?
    var retailerLinks: [RetailerPricePoint] = []
    var wishlistPriceHistory: [PriceHistoryEntry] = []

    // MARK: Wishlist Intelligence

    var wishlistTargetPrice: Double?
    var wishlistPriority: WishlistPriority = .medium
    var purchaseUrgency: PurchaseUrgency = .noRush
    var oopRiskLevel: OOPRiskLevel = .low
    var reasonWanted: String?
    var expectedReleaseDate: Date?
    var duplicateDisposition: DuplicateDisposition = .keep

    // MARK: Tagging / Grouping

    var customTags: [String] = []
    var franchiseName: String?
    var boxSetName: String?
    var isBoxSet: Bool = false
    var parentBoxSetID: UUID?

    // MARK: Loans

    var isLoanedOut: Bool = false
    var loanedTo: String?
    var loanedDate: Date?
    var dueDate: Date?
    var loanNotes: String?

    // MARK: Physical Storage

    var storageLocationID: UUID?

    // MARK: Dates / Audit

    var acquiredDate: Date?
    var dateCreated: Date = Date()
    var dateModified: Date = Date()

    // MARK: Notes / Cached Stats

    var collectorNotes: String?
    var timesWatched: Int = 0
    var lastWatchedDate: Date?

    // MARK: - Computed Properties

    /// Unique key that groups all editions of the same film.
    var filmKey: String {
        let base = (originalTitle ?? title).lowercased()
            .trimmingCharacters(in: .whitespaces)
        if let yr = year { return "\(base)_\(yr)" }
        return base
    }

    /// True when the edition has meaningful premium A/V specs.
    var hasPremiumSpecs: Bool {
        hasDolbyVision || hasHDR10Plus || hasDolbyAtmos || hasDTSX || hasIMAXScenes || hasIMAXEnhanced
    }

    /// Most recent purchase price paid.
    var lastPaidPrice: Double? {
        pricePaidHistory.sorted { $0.date > $1.date }.first?.price ?? purchasePrice
    }

    /// Disc has been sealed and untouched for more than 6 months.
    var sealedLongTerm: Bool {
        guard openWatchStatus == .sealed, let acquired = acquiredDate else { return false }
        let sixMonths: TimeInterval = 182 * 24 * 60 * 60
        return Date().timeIntervalSince(acquired) > sixMonths
    }

    /// True when the best known current price is at or below the wishlist target.
    var underTargetPrice: Bool {
        guard let target = wishlistTargetPrice, let best = bestCurrentPrice else { return false }
        return best <= target
    }

    /// How much money would be saved vs target if purchased today.
    var targetSavingsText: String? {
        guard let target = wishlistTargetPrice, let best = bestCurrentPrice else { return nil }
        let gap = target - best
        if gap >= 0 {
            return String(format: "$%.2f under target", gap)
        } else {
            return String(format: "$%.2f over target", abs(gap))
        }
    }

    /// Effective value: prefer market median, else estimatedValue, else purchasePrice.
    var effectiveValue: Double? {
        marketStats?.medianOrAverage ?? estimatedValue ?? lastPaidPrice
    }

    /// Returns the retailer with the lowest current in-stock price.
    var bestRetailer: RetailerPricePoint? {
        retailerLinks.filter(\.isInStock).min(by: { $0.price < $1.price })
    }

    var bestCurrentPrice: Double? {
        bestRetailer?.price ?? lowestKnownPrice
    }

    var lowestSeenRetailerPrice: Double? {
        retailerLinks.map(\.price).min()
    }

    /// Gap between current best price and wishlist target.
    var targetGap: Double? {
        guard let target = wishlistTargetPrice, let best = bestCurrentPrice else { return nil }
        return best - target
    }

    /// Best price drop across all retailer links.
    var bestRetailerPriceDrop: Double? {
        guard let best = bestCurrentPrice,
              let highest = retailerLinks.map(\.price).max(),
              highest > best else { return nil }
        return highest - best
    }

    /// Price history for charting (combines paid + wishlist history).
    var priceHistorySeries: [PriceHistoryEntry] {
        (pricePaidHistory + wishlistPriceHistory).sorted { $0.date < $1.date }
    }

    // MARK: - Buy Recommendation

    var buyRecommendation: BuyRecommendation {
        guard collectionStatus == .wishlist else { return .passForNow }

        if oopRiskLevel == .critical { return .oop }
        if let expected = expectedReleaseDate, expected > Date() { return .preorder }

        switch purchaseUrgency {
        case .buyImmediately, .buyNow:
            return .buyNow
        case .buyWhenReady:
            return underTargetPrice ? .buyNow : .waitForSale
        case .waitForSale:
            return .waitForSale
        case .noRush:
            return .passForNow
        }
    }

    var recommendationReason: String {
        switch buyRecommendation {
        case .buyNow:
            if let savings = targetSavingsText { return "Price is \(savings)" }
            return "Urgency is high — consider buying now"
        case .waitForSale:
            if let gap = targetGap, gap > 0 {
                return String(format: "$%.2f above your target", gap)
            }
            return "Waiting for a better price"
        case .passForNow:
            return "Low priority — no rush"
        case .preorder:
            if let date = expectedReleaseDate {
                return "Releases \(date.formatted(.dateTime.month(.abbreviated).day().year()))"
            }
            return "Not yet released"
        case .oop:
            return "Out of print — buy if you find it"
        }
    }
}

// MARK: - Display Helpers

extension MovieEdition {
    var displayTitle: String {
        if let ed = editionTitle, !ed.isEmpty { return "\(title) – \(ed)" }
        return title
    }

    var yearString: String? {
        year.map { String($0) }
    }

    var specChips: [String] {
        var chips: [String] = []
        if hasDolbyVision { chips.append("Dolby Vision") }
        if hasHDR10Plus { chips.append("HDR10+") }
        if hasHDR10 { chips.append("HDR10") }
        if hasDolbyAtmos { chips.append("Atmos") }
        if hasDTSX { chips.append("DTS:X") }
        if hasIMAXScenes { chips.append("IMAX") }
        if hasIMAXEnhanced { chips.append("IMAX Enhanced") }
        return chips
    }
}

// MARK: - Sample Data

extension MovieEdition {
    static let sampleOwned = MovieEdition(
        title: "Blade Runner 2049",
        year: 2017,
        editionTitle: "4K UHD Steelbook",
        format: .uhd4K,
        editionType: .steelbook,
        collectionStatus: .owned,
        openWatchStatus: .openWatched,
        watchStatus: .watchedThisEdition,
        isBlindBuy: false,
        isFavorite: true,
        hasDolbyVision: true,
        hasDolbyAtmos: true,
        hasIMAXScenes: true,
        purchasePrice: 34.99,
        estimatedValue: 45.00,
        labelName: "Sony Pictures",
        accentHex: "#1A237E",
        timesWatched: 3
    )

    static let sampleWishlist = MovieEdition(
        title: "Alien",
        year: 1979,
        editionTitle: "Collector's Edition",
        format: .uhd4K,
        editionType: .collectorsEdition,
        collectionStatus: .wishlist,
        isBlindBuy: false,
        hasDolbyVision: true,
        hasDolbyAtmos: true,
        wishlistTargetPrice: 29.99,
        wishlistPriority: .high,
        purchaseUrgency: .buyNow,
        oopRiskLevel: .moderate,
        lowestKnownPrice: 31.99,
        labelName: "Scream Factory",
        accentHex: "#B71C1C"
    )

    static let sampleSealed = MovieEdition(
        title: "Dune: Part Two",
        year: 2024,
        editionTitle: "Limited Edition Steelbook",
        format: .uhd4K,
        editionType: .steelbook,
        collectionStatus: .owned,
        openWatchStatus: .sealed,
        watchStatus: .unwatched,
        isBlindBuy: true,
        hasDolbyVision: true,
        hasHDR10Plus: true,
        hasDolbyAtmos: true,
        hasIMAXScenes: true,
        purchasePrice: 49.99,
        estimatedValue: 65.00,
        labelName: "Warner Bros.",
        accentHex: "#4A148C",
        acquiredDate: Calendar.current.date(byAdding: .month, value: -8, to: Date())
    )
}

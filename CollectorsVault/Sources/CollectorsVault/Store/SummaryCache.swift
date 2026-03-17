import Foundation

/// Cached aggregated statistics derived from the vault data.
///
/// Updated only when source data changes — not recalculated on every view render.
/// Keeps expensive aggregations off the hot path.
@MainActor
final class SummaryCache: ObservableObject {

    // MARK: - Collection Counts

    @Published var totalOwned: Int = 0
    @Published var totalWishlist: Int = 0
    @Published var totalOnOrder: Int = 0
    @Published var totalBacklog: Int = 0  // owned + unwatched
    @Published var totalSealed: Int = 0
    @Published var totalBlindBuys: Int = 0
    @Published var totalBlindBuysWatched: Int = 0
    @Published var totalFavorites: Int = 0
    @Published var totalLoaned: Int = 0
    @Published var totalOverdueLoans: Int = 0
    @Published var totalPremiumSpecs: Int = 0

    // MARK: - Financial

    @Published var totalSpend: Double = 0
    @Published var totalSales: Double = 0
    @Published var estimatedCollectionValue: Double = 0
    @Published var wishlistValuePressure: Double = 0
    @Published var preorderPressureThisMonth: Double = 0

    // MARK: - Derived Rates

    @Published var blindBuyHitRate: Double = 0  // 0.0 – 1.0
    @Published var averageRating: Double? = nil
    @Published var averagePurchaseToFirstWatchDays: Double? = nil

    // MARK: - Wishlist Intelligence

    @Published var buyNowCount: Int = 0
    @Published var priceDropCount: Int = 0

    // MARK: - Insights

    @Published var insights: [AnalyticsInsight] = []

    // MARK: - Update

    func update(
        editions: [MovieEdition],
        orders: [OrderItem],
        watchEvents: [WatchEvent],
        transactions: [Transaction],
        loanRecords: [LoanRecord]
    ) {
        let owned = editions.filter { $0.collectionStatus == .owned }
        let wishlist = editions.filter { $0.collectionStatus == .wishlist }
        let onOrder = orders.filter(\.isActive)

        totalOwned = owned.count
        totalWishlist = wishlist.count
        totalOnOrder = onOrder.count
        totalBacklog = owned.filter { $0.watchStatus == .unwatched }.count
        totalSealed = owned.filter { $0.openWatchStatus == .sealed }.count
        totalBlindBuys = owned.filter(\.isBlindBuy).count
        totalBlindBuysWatched = owned.filter { $0.isBlindBuy && $0.watchStatus == .watchedThisEdition }.count
        totalFavorites = owned.filter(\.isFavorite).count
        totalPremiumSpecs = owned.filter(\.hasPremiumSpecs).count

        // Loans
        let activeLoans = loanRecords.filter { !$0.isReturned }
        totalLoaned = activeLoans.count
        totalOverdueLoans = activeLoans.filter(\.isOverdue).count

        // Financial
        totalSpend = transactions.filter { !$0.isInflow }.reduce(0) { $0 + $1.amount }
        totalSales = transactions.filter(\.isInflow).reduce(0) { $0 + $1.amount }
        estimatedCollectionValue = owned.compactMap(\.effectiveValue).reduce(0, +)
        wishlistValuePressure = wishlist.compactMap(\.bestCurrentPrice).reduce(0, +)

        // Preorder pressure this month
        let now = Date()
        let calendar = Calendar.current
        let thisMonth = calendar.component(.month, from: now)
        let thisYear = calendar.component(.year, from: now)
        preorderPressureThisMonth = onOrder
            .filter { order in
                guard let charge = order.estimatedChargeDate ?? order.releaseDate else { return false }
                return calendar.component(.month, from: charge) == thisMonth
                    && calendar.component(.year, from: charge) == thisYear
            }
            .reduce(0) { $0 + $1.totalCost }

        // Blind buy hit rate
        blindBuyHitRate = totalBlindBuys > 0
            ? Double(totalBlindBuysWatched) / Double(totalBlindBuys)
            : 0

        // Average rating
        let ratings = watchEvents.compactMap(\.ratingOutOfFive)
        averageRating = ratings.isEmpty ? nil : Double(ratings.reduce(0, +)) / Double(ratings.count)

        // Buy-now wishlist candidates
        buyNowCount = wishlist.filter { $0.buyRecommendation == .buyNow }.count

        // Price drops (items where best price < lowestKnownPrice recorded earlier)
        priceDropCount = wishlist.filter { ed in
            guard let best = ed.bestCurrentPrice,
                  let lowest = ed.lowestKnownPrice else { return false }
            return best < lowest
        }.count

        updateInsights(owned: owned, wishlist: wishlist)
    }

    // MARK: - Insights Generation

    private func updateInsights(owned: [MovieEdition], wishlist: [MovieEdition]) {
        var fresh: [AnalyticsInsight] = []

        if totalBacklog > 0 {
            fresh.append(AnalyticsInsight(
                headline: "You have \(totalBacklog) unwatched title\(totalBacklog == 1 ? "" : "s")",
                detail: "Your backlog is waiting.",
                systemImage: "tray.fill",
                accentHex: "#64B5F6"
            ))
        }

        if totalBlindBuys > 0 {
            let pct = Int(blindBuyHitRate * 100)
            fresh.append(AnalyticsInsight(
                headline: "\(pct)% blind buy hit rate",
                detail: "\(totalBlindBuysWatched) of \(totalBlindBuys) blind buys watched and liked.",
                systemImage: "questionmark.circle.fill",
                accentHex: "#FFB74D"
            ))
        }

        if buyNowCount > 0 {
            fresh.append(AnalyticsInsight(
                headline: "\(buyNowCount) wishlist title\(buyNowCount == 1 ? "" : "s") ready to buy",
                detail: "Prices are at or below your targets.",
                systemImage: "bolt.fill",
                accentHex: "#A5D6A7"
            ))
        }

        if totalOverdueLoans > 0 {
            fresh.append(AnalyticsInsight(
                headline: "\(totalOverdueLoans) overdue loan\(totalOverdueLoans == 1 ? "" : "s")",
                detail: "Time to follow up.",
                systemImage: "exclamationmark.circle.fill",
                accentHex: "#EF5350"
            ))
        }

        if totalSealed > 0 {
            let sealedLong = owned.filter(\.sealedLongTerm).count
            if sealedLong > 0 {
                fresh.append(AnalyticsInsight(
                    headline: "\(sealedLong) title\(sealedLong == 1 ? "" : "s") sealed over 6 months",
                    detail: "Consider opening your long-term backlog.",
                    systemImage: "lock.fill",
                    accentHex: "#CE93D8"
                ))
            }
        }

        insights = fresh
    }
}

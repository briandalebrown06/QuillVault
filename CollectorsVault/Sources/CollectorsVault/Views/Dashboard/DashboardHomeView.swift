import SwiftUI
import Charts

// MARK: - DashboardHomeView

/// The collector brain homepage.
///
/// Surfaces: pinned metrics grid, wishlist radar / buy-now alerts,
/// preorder pressure, release calendar, analytics insights,
/// and saved report shortcuts.
struct DashboardHomeView: View {
    @EnvironmentObject private var store: VaultStore

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Pinned metrics grid
                    MetricsGridSection()

                    // Insights strip
                    if !store.summary.insights.isEmpty {
                        InsightsSection()
                    }

                    // Wishlist radar / buy now
                    if store.summary.buyNowCount > 0 {
                        BuyNowRadarSection()
                    }

                    // Preorder pressure
                    if store.summary.totalOnOrder > 0 {
                        PreorderPressureSection()
                    }

                    // Smart collection shortcuts
                    SmartCollectionShortcutsSection()

                    // Financial summary
                    FinancialSummarySection()
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 100)
            }
            .navigationTitle("Vault")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.black.ignoresSafeArea())
        }
    }
}

// MARK: - Metrics Grid

private struct MetricsGridSection: View {
    @EnvironmentObject private var store: VaultStore

    private let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            MetricTile(value: "\(store.summary.totalOwned)", label: "Owned", icon: "opticaldisc.fill", accent: "#90CAF9")
            MetricTile(value: "\(store.summary.totalWishlist)", label: "Wishlist", icon: "heart.fill", accent: "#F48FB1")
            MetricTile(value: "\(store.summary.totalOnOrder)", label: "On Order", icon: "cart.fill", accent: "#A5D6A7")
            MetricTile(value: "\(store.summary.totalBacklog)", label: "Backlog", icon: "tray.fill", accent: "#FFB74D")
            MetricTile(
                value: String(format: "%.0f%%", store.summary.blindBuyHitRate * 100),
                label: "Blind Buy",
                icon: "questionmark.circle.fill",
                accent: "#CE93D8"
            )
            MetricTile(
                value: store.summary.estimatedCollectionValue > 0
                    ? String(format: "$%.0f", store.summary.estimatedCollectionValue)
                    : "—",
                label: "Est. Value",
                icon: "dollarsign.circle.fill",
                accent: "#FFD54F"
            )
        }
    }
}

private struct MetricTile: View {
    let value: String
    let label: String
    let icon: String
    let accent: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color(hex: accent))

            Text(value)
                .font(.title3.bold().monospacedDigit())
                .foregroundStyle(.white)

            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color(hex: accent).opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Insights

private struct InsightsSection: View {
    @EnvironmentObject private var store: VaultStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Insights", icon: "lightbulb.fill")

            ForEach(store.summary.insights) { insight in
                InsightCard(insight: insight)
            }
        }
    }
}

private struct InsightCard: View {
    let insight: AnalyticsInsight

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: insight.systemImage)
                .font(.title3)
                .foregroundStyle(Color(hex: insight.accentHex))
                .frame(width: 36)

            VStack(alignment: .leading, spacing: 3) {
                Text(insight.headline)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                if let detail = insight.detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: insight.accentHex).opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Buy Now Radar

private struct BuyNowRadarSection: View {
    @EnvironmentObject private var store: VaultStore

    private var buyNowEditions: [MovieEdition] {
        store.editions(for: .buyNowCandidates).prefix(5).map { $0 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Buy Now", icon: "bolt.fill", accent: "#A5D6A7")

            ForEach(buyNowEditions) { edition in
                NavigationLink(destination: ItemDetailView(edition: edition)) {
                    BuyNowRow(edition: edition)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct BuyNowRow: View {
    let edition: MovieEdition

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(edition.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                if let label = edition.labelName {
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                if let price = edition.bestCurrentPrice {
                    Text(String(format: "$%.2f", price))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color(hex: "#A5D6A7"))
                }
                if let savings = edition.targetSavingsText {
                    Text(savings)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Preorder Pressure

private struct PreorderPressureSection: View {
    @EnvironmentObject private var store: VaultStore

    private var upcomingOrders: [OrderItem] {
        store.orders.filter(\.isActive).sorted { lhs, rhs in
            (lhs.releaseDate ?? .distantFuture) < (rhs.releaseDate ?? .distantFuture)
        }.prefix(4).map { $0 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SectionHeader(title: "Preorders", icon: "calendar.badge.clock", accent: "#CE93D8")
                Spacer()
                if store.summary.preorderPressureThisMonth > 0 {
                    Text(String(format: "$%.0f this month", store.summary.preorderPressureThisMonth))
                        .font(.caption)
                        .foregroundStyle(Color(hex: "#FFB74D"))
                }
            }

            ForEach(upcomingOrders) { order in
                OrderRowCompact(order: order)
            }
        }
    }
}

private struct OrderRowCompact: View {
    let order: OrderItem

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(order.displayTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(order.retailer)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "$%.2f", order.totalCost))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                if let days = order.daysUntilRelease {
                    Text("\(days)d")
                        .font(.caption2)
                        .foregroundStyle(days <= 7 ? Color(hex: "#FFB74D") : .secondary)
                }
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Smart Collection Shortcuts

private struct SmartCollectionShortcutsSection: View {
    @EnvironmentObject private var store: VaultStore

    private let kinds: [SmartCollectionKind] = [
        .blindBuysUnwatched, .sealedLongTerm, .premiumSpecs, .highRiskWishlist
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Smart Collections", icon: "sparkles")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(kinds, id: \.self) { kind in
                    NavigationLink(destination: SmartCollectionView(kind: kind)) {
                        SmartCollectionTile(
                            kind: kind,
                            count: store.editions(for: kind).count
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct SmartCollectionTile: View {
    let kind: SmartCollectionKind
    let count: Int

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: kind.systemImage)
                .font(.title3)
                .foregroundStyle(Color(hex: "#90CAF9"))

            VStack(alignment: .leading, spacing: 3) {
                Text("\(count)")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(.white)
                Text(kind.displayName)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()
        }
        .padding(12)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Financial Summary

private struct FinancialSummarySection: View {
    @EnvironmentObject private var store: VaultStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Financials", icon: "creditcard.fill")

            HStack(spacing: 10) {
                FinancialTile(
                    label: "Spent",
                    value: store.summary.totalSpend,
                    accent: "#EF5350"
                )
                FinancialTile(
                    label: "Recouped",
                    value: store.summary.totalSales,
                    accent: "#A5D6A7"
                )
                FinancialTile(
                    label: "Net",
                    value: store.summary.totalSales - store.summary.totalSpend,
                    accent: "#FFB74D"
                )
            }
        }
    }
}

private struct FinancialTile: View {
    let label: String
    let value: Double
    let accent: String

    var body: some View {
        VStack(spacing: 5) {
            Text(String(format: "$%.0f", abs(value)))
                .font(.headline.monospacedDigit())
                .foregroundStyle(Color(hex: accent))
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(hex: accent).opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    var icon: String? = nil
    var accent: String = "#90CAF9"

    var body: some View {
        HStack(spacing: 6) {
            if let icon {
                Image(systemName: icon)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color(hex: accent))
            }
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)
        }
    }
}

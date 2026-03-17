import SwiftUI

// MARK: - WishlistHomeView

/// Dedicated wishlist intelligence screen.
/// Not a passive list — a buying strategy control panel.
struct WishlistHomeView: View {
    @EnvironmentObject private var store: VaultStore
    @State private var sortMode: SortMode = .urgency
    @State private var filterBuyNow = false
    @State private var filterUnderTarget = false
    @State private var searchText = ""

    private var wishlistEditions: [MovieEdition] {
        var result = store.editions.filter { $0.collectionStatus == .wishlist }

        if filterBuyNow { result = result.filter { $0.buyRecommendation == .buyNow } }
        if filterUnderTarget { result = result.filter(\.underTargetPrice) }

        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter { $0.title.lowercased().contains(q) }
        }

        return result.sorted(by: sortComparator)
    }

    private var sortComparator: (MovieEdition, MovieEdition) -> Bool {
        switch sortMode {
        case .titleAZ: return { $0.title < $1.title }
        case .wishlistPriority: return { $0.wishlistPriority > $1.wishlistPriority }
        case .urgency: return { $0.purchaseUrgency > $1.purchaseUrgency }
        case .targetGap: return {
            let a = $0.targetGap ?? .greatestFiniteMagnitude
            let b = $1.targetGap ?? .greatestFiniteMagnitude
            return a < b
        }
        case .oopRisk: return { $0.oopRiskLevel > $1.oopRiskLevel }
        default: return { $0.title < $1.title }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Summary bar
                WishlistSummaryBar()

                // Filter strip
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterToggle(label: "Buy Now", icon: "bolt.fill", isOn: $filterBuyNow, accent: "#A5D6A7")
                        FilterToggle(label: "Under Target", icon: "target", isOn: $filterUnderTarget, accent: "#90CAF9")

                        Spacer()

                        Menu {
                            Button("Urgency") { sortMode = .urgency }
                            Button("Priority") { sortMode = .wishlistPriority }
                            Button("Target Gap") { sortMode = .targetGap }
                            Button("OOP Risk") { sortMode = .oopRisk }
                            Button("Title A–Z") { sortMode = .titleAZ }
                        } label: {
                            Label("Sort", systemImage: "arrow.up.arrow.down")
                                .font(.caption.weight(.medium))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Color.white.opacity(0.05))
                                .clipShape(Capsule())
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }

                // List
                if wishlistEditions.isEmpty {
                    Spacer()
                    Text("No wishlist items")
                        .foregroundStyle(.secondary)
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(wishlistEditions) { edition in
                                NavigationLink(destination: ItemDetailView(edition: edition)) {
                                    WishlistItemRow(edition: edition)
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, 16)
                            }
                        }
                        .padding(.bottom, 100)
                        .padding(.top, 8)
                    }
                }
            }
            .navigationTitle("Wishlist")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.black.ignoresSafeArea())
            .searchable(text: $searchText, prompt: "Search wishlist…")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        // Add to wishlist
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }
}

// MARK: - Wishlist Summary Bar

private struct WishlistSummaryBar: View {
    @EnvironmentObject private var store: VaultStore

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                SummaryPill(
                    value: "\(store.summary.totalWishlist)",
                    label: "Items",
                    accent: "#90CAF9"
                )
                SummaryPill(
                    value: "\(store.summary.buyNowCount)",
                    label: "Buy Now",
                    accent: "#A5D6A7"
                )
                SummaryPill(
                    value: store.summary.wishlistValuePressure > 0
                        ? String(format: "$%.0f", store.summary.wishlistValuePressure)
                        : "—",
                    label: "Total Value",
                    accent: "#FFB74D"
                )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }
}

private struct SummaryPill: View {
    let value: String
    let label: String
    let accent: String

    var body: some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundStyle(Color(hex: accent))
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color(hex: accent).opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Wishlist Item Row

private struct WishlistItemRow: View {
    let edition: MovieEdition

    var body: some View {
        HStack(spacing: 14) {
            CoverArtView(edition: edition)
                .frame(width: 50, height: 74)
                .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(edition.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Spacer()
                    BuyRecommendationBadge(recommendation: edition.buyRecommendation)
                }

                if let label = edition.labelName {
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 8) {
                    FormatChip(format: edition.format)

                    Spacer()

                    if let price = edition.bestCurrentPrice {
                        Text(String(format: "$%.2f", price))
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(edition.underTargetPrice ? Color(hex: "#A5D6A7") : .white)
                    }

                    if let target = edition.wishlistTargetPrice {
                        Text(String(format: "/ $%.2f", target))
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }

                HStack(spacing: 8) {
                    Text(edition.wishlistPriority.displayName)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    Text("·")
                        .foregroundStyle(.quaternary)
                    Text(edition.oopRiskLevel.displayName + " OOP Risk")
                        .font(.caption2)
                        .foregroundStyle(Color(hex: edition.oopRiskLevel.color))
                }
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Filter Toggle

private struct FilterToggle: View {
    let label: String
    let icon: String
    @Binding var isOn: Bool
    let accent: String

    var body: some View {
        Button {
            withAnimation { isOn.toggle() }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.caption)
                Text(label)
                    .font(.caption.weight(.medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isOn ? Color(hex: accent).opacity(0.2) : Color.white.opacity(0.05))
            .foregroundStyle(isOn ? Color(hex: accent) : .secondary)
            .clipShape(Capsule())
        }
    }
}

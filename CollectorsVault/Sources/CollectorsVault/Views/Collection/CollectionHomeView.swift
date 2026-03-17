import SwiftUI

// MARK: - CollectionHomeView

/// The main vault browser. Supports search, filters, sort modes,
/// grouped/list layouts, and bulk selection.
struct CollectionHomeView: View {
    @EnvironmentObject private var store: VaultStore

    @State private var searchText = ""
    @State private var selectedFilter: FilterMode = .owned
    @State private var sortMode: SortMode = .titleAZ
    @State private var isGridLayout = false
    @State private var showAddSheet = false
    @State private var bulkMode = false
    @State private var selectedIDs = Set<UUID>()

    enum FilterMode: String, CaseIterable, Identifiable {
        case all = "All"
        case owned = "Owned"
        case wishlist = "Wishlist"
        case blindBuys = "Blind Buys"
        case unwatched = "Unwatched"
        case premiumSpecs = "Premium"
        case buyNow = "Buy Now"

        var id: String { rawValue }
    }

    private var filteredEditions: [MovieEdition] {
        var result = store.editions

        switch selectedFilter {
        case .all: break
        case .owned: result = result.filter { $0.collectionStatus == .owned }
        case .wishlist: result = result.filter { $0.collectionStatus == .wishlist }
        case .blindBuys: result = result.filter { $0.isBlindBuy && $0.collectionStatus == .owned }
        case .unwatched: result = result.filter { $0.watchStatus == .unwatched && $0.collectionStatus == .owned }
        case .premiumSpecs: result = result.filter(\.hasPremiumSpecs)
        case .buyNow: result = result.filter { $0.collectionStatus == .wishlist && $0.buyRecommendation == .buyNow }
        }

        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(q) ||
                ($0.editionTitle?.lowercased().contains(q) ?? false) ||
                ($0.labelName?.lowercased().contains(q) ?? false)
            }
        }

        return result.sorted(by: sortComparator)
    }

    private var sortComparator: (MovieEdition, MovieEdition) -> Bool {
        switch sortMode {
        case .titleAZ: return { $0.title < $1.title }
        case .titleZA: return { $0.title > $1.title }
        case .yearNewest: return { ($0.year ?? 0) > ($1.year ?? 0) }
        case .yearOldest: return { ($0.year ?? 0) < ($1.year ?? 0) }
        case .acquiredNewest: return { ($0.acquiredDate ?? $0.dateCreated) > ($1.acquiredDate ?? $1.dateCreated) }
        case .acquiredOldest: return { ($0.acquiredDate ?? $0.dateCreated) < ($1.acquiredDate ?? $1.dateCreated) }
        case .priceHighLow: return { ($0.lastPaidPrice ?? 0) > ($1.lastPaidPrice ?? 0) }
        case .valuHighLow: return { ($0.effectiveValue ?? 0) > ($1.effectiveValue ?? 0) }
        case .label: return { ($0.labelName ?? "") < ($1.labelName ?? "") }
        case .watchedFirst: return { $0.timesWatched > $1.timesWatched }
        case .unwatchedFirst: return { $0.timesWatched < $1.timesWatched }
        case .wishlistPriority: return { $0.wishlistPriority > $1.wishlistPriority }
        case .urgency: return { $0.purchaseUrgency > $1.purchaseUrgency }
        case .targetGap: return { ($0.targetGap ?? .greatestFiniteMagnitude) < ($1.targetGap ?? .greatestFiniteMagnitude) }
        case .oopRisk: return { $0.oopRiskLevel > $1.oopRiskLevel }
        case .releaseDate: return { ($0.expectedReleaseDate ?? .distantFuture) < ($1.expectedReleaseDate ?? .distantFuture) }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter bar
                FilterBar(selected: $selectedFilter)

                // Results list
                if filteredEditions.isEmpty {
                    EmptyStateView(filter: selectedFilter, query: searchText)
                } else if isGridLayout {
                    CollectionGrid(editions: filteredEditions, bulkMode: bulkMode, selectedIDs: $selectedIDs)
                } else {
                    CollectionList(editions: filteredEditions, bulkMode: bulkMode, selectedIDs: $selectedIDs)
                }
            }
            .navigationTitle("Collection")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.black.ignoresSafeArea())
            .searchable(text: $searchText, prompt: "Search title, label, edition…")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button {
                        withAnimation { isGridLayout.toggle() }
                    } label: {
                        Image(systemName: isGridLayout ? "list.bullet" : "square.grid.2x2")
                    }

                    Menu {
                        ForEach(SortMode.allCases) { mode in
                            Button(mode.displayName) { sortMode = mode }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                    }

                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                ItemEditorView(mode: .new)
            }
        }
    }
}

// MARK: - Filter Bar

private struct FilterBar: View {
    @Binding var selected: CollectionHomeView.FilterMode

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(CollectionHomeView.FilterMode.allCases) { mode in
                    Button(mode.rawValue) {
                        selected = mode
                    }
                    .font(.subheadline.weight(selected == mode ? .semibold : .regular))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(selected == mode ? Color(hex: "#90CAF9").opacity(0.2) : Color.white.opacity(0.05))
                    .foregroundStyle(selected == mode ? Color(hex: "#90CAF9") : .secondary)
                    .clipShape(Capsule())
                    .animation(.easeInOut(duration: 0.15), value: selected)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }
}

// MARK: - Collection List

private struct CollectionList: View {
    let editions: [MovieEdition]
    let bulkMode: Bool
    @Binding var selectedIDs: Set<UUID>

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(editions) { edition in
                    NavigationLink(destination: ItemDetailView(edition: edition)) {
                        CollectorCard(edition: edition)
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

// MARK: - Collection Grid

private struct CollectionGrid: View {
    let editions: [MovieEdition]
    let bulkMode: Bool
    @Binding var selectedIDs: Set<UUID>

    private let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(editions) { edition in
                    NavigationLink(destination: ItemDetailView(edition: edition)) {
                        GridItemTile(edition: edition)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
            .padding(.bottom, 100)
        }
    }
}

private struct GridItemTile: View {
    let edition: MovieEdition

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CoverArtView(edition: edition)
                .frame(height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(edition.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(2)

            FormatChip(format: edition.format)
        }
    }
}

// MARK: - Empty State

private struct EmptyStateView: View {
    let filter: CollectionHomeView.FilterMode
    let query: String

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "opticaldisc")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text(query.isEmpty ? "No \(filter.rawValue) items" : "No results for "\(query)"")
                .font(.headline)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

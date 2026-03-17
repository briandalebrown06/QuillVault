import Foundation
import Combine

// MARK: - VaultStore

/// Central data store for CollectorsVault.
///
/// Responsibilities:
///   - Owns all published collection data arrays
///   - Coordinates async loading via PersistenceController
///   - Delegates image management to ImageStore
///   - Keeps SummaryCache up-to-date when data changes
///   - Provides CRUD for all domain types
///   - Debounces saves to avoid write storms
///
/// What it intentionally does NOT do:
///   - Encode/decode images inline (ImageStore owns that)
///   - Perform heavy analytics inline (SummaryCache owns aggregates)
///   - Run import/export logic inline (ImportExportService owns that)
@MainActor
final class VaultStore: ObservableObject {

    // MARK: - State

    @Published private(set) var isLoading: Bool = true
    @Published private(set) var loadError: String?

    // MARK: - Data

    @Published var editions: [MovieEdition] = [] {
        didSet { scheduleSave(\.editions); refreshSummary() }
    }
    @Published var orders: [OrderItem] = [] {
        didSet { scheduleSave(\.orders); refreshSummary() }
    }
    @Published var watchEvents: [WatchEvent] = [] {
        didSet { scheduleSave(\.watchEvents); refreshSummary() }
    }
    @Published var transactions: [Transaction] = [] {
        didSet { scheduleSave(\.transactions); refreshSummary() }
    }
    @Published var storageLocations: [StorageLocation] = [] {
        didSet { scheduleSave(\.storageLocations) }
    }
    @Published var loanRecords: [LoanRecord] = [] {
        didSet { scheduleSave(\.loanRecords); refreshSummary() }
    }
    @Published var dashboardConfig: DashboardConfig = DashboardConfig() {
        didSet { scheduleSave(\.dashboardConfig) }
    }
    @Published var savedFilters: [SavedAdvancedFilter] = [] {
        didSet { scheduleSave(\.savedFilters) }
    }
    @Published var savedReports: [SavedAnalyticsReport] = [] {
        didSet { scheduleSave(\.savedReports) }
    }
    @Published var barcodeHistory: [String] = [] {
        didSet { scheduleSave(\.barcodeHistory) }
    }

    // MARK: - Sub-systems

    let summary = SummaryCache()
    let imageStore = ImageStore()
    let persistence = PersistenceController()

    // MARK: - Toast

    @Published var toastMessage: String?
    @Published var toastSystemImage: String?

    // MARK: - Save Debounce

    private var saveTimers: [String: Task<Void, Never>] = [:]

    // MARK: - Load

    func loadVault() async {
        isLoading = true
        loadError = nil

        do {
            async let editionsResult = persistence.loadEditions()
            async let ordersResult = persistence.loadOrders()
            async let watchResult = persistence.loadWatchEvents()
            async let txResult = persistence.loadTransactions()
            async let locResult = persistence.loadStorageLocations()
            async let loanResult = persistence.loadLoanRecords()
            async let dashResult = persistence.loadDashboardConfig()
            async let filtersResult = persistence.loadSavedFilters()
            async let reportsResult = persistence.loadSavedReports()
            async let barcodeResult = persistence.loadBarcodeHistory()

            editions = try await editionsResult
            orders = try await ordersResult
            watchEvents = try await watchResult
            transactions = try await txResult
            storageLocations = try await locResult
            loanRecords = try await loanResult
            dashboardConfig = try await dashResult
            savedFilters = try await filtersResult
            savedReports = try await reportsResult
            barcodeHistory = try await barcodeResult

        } catch {
            loadError = error.localizedDescription
        }

        isLoading = false
        refreshSummary()
    }

    // MARK: - Summary

    private func refreshSummary() {
        summary.update(
            editions: editions,
            orders: orders,
            watchEvents: watchEvents,
            transactions: transactions,
            loanRecords: loanRecords
        )
    }

    // MARK: - Debounced Save

    /// Schedules a save with a short debounce to coalesce rapid changes.
    private func scheduleSave(_ keyPath: KeyPath<VaultStore, any Any>) {
        let key = String(describing: keyPath)
        saveTimers[key]?.cancel()
        saveTimers[key] = Task {
            try? await Task.sleep(nanoseconds: 500_000_000) // 0.5s debounce
            guard !Task.isCancelled else { return }
            await persistAll()
        }
    }

    private func persistAll() async {
        do {
            try await persistence.saveEditions(editions)
            try await persistence.saveOrders(orders)
            try await persistence.saveWatchEvents(watchEvents)
            try await persistence.saveTransactions(transactions)
            try await persistence.saveStorageLocations(storageLocations)
            try await persistence.saveLoanRecords(loanRecords)
            try await persistence.saveDashboardConfig(dashboardConfig)
            try await persistence.saveSavedFilters(savedFilters)
            try await persistence.saveSavedReports(savedReports)
            try await persistence.saveBarcodeHistory(barcodeHistory)
        } catch {
            loadError = "Save error: \(error.localizedDescription)"
        }
    }

    // MARK: - CRUD: Editions

    func addEdition(_ edition: MovieEdition) {
        editions.append(edition)
        showToast("Added \(edition.title)", systemImage: "plus.circle.fill")
    }

    func updateEdition(_ edition: MovieEdition) {
        guard let idx = editions.firstIndex(where: { $0.id == edition.id }) else { return }
        var updated = edition
        updated.dateModified = Date()
        editions[idx] = updated
    }

    func deleteEdition(id: UUID) {
        editions.removeAll { $0.id == id }
        loanRecords.removeAll { $0.editionID == id }
        imageStore.deleteImage(forEditionID: id)
    }

    func deleteEditions(ids: Set<UUID>) {
        for id in ids {
            imageStore.deleteImage(forEditionID: id)
        }
        editions.removeAll { ids.contains($0.id) }
        loanRecords.removeAll { ids.contains($0.editionID) }
    }

    // MARK: - CRUD: Orders

    func addOrder(_ order: OrderItem) {
        orders.append(order)
        showToast("Order added", systemImage: "cart.fill")
    }

    func updateOrder(_ order: OrderItem) {
        guard let idx = orders.firstIndex(where: { $0.id == order.id }) else { return }
        var updated = order
        updated.dateModified = Date()
        orders[idx] = updated
    }

    func deleteOrder(id: UUID) {
        orders.removeAll { $0.id == id }
    }

    /// Converts a delivered order into an owned edition.
    func convertOrderToOwned(_ order: OrderItem) {
        var updated = order
        updated.orderStatus = .delivered
        updated.deliveredDate = Date()
        updateOrder(updated)

        if let linkedID = order.linkedEditionID,
           let idx = editions.firstIndex(where: { $0.id == linkedID }) {
            editions[idx].collectionStatus = .owned
            editions[idx].acquiredDate = Date()
            editions[idx].purchasePrice = order.totalCost
        }
        showToast("Marked as delivered", systemImage: "checkmark.seal.fill")
    }

    // MARK: - CRUD: Watch Events

    func logWatch(editionID: UUID?, filmKey: String, source: WatchSourceType, rating: Int?, notes: String?) {
        let existingWatches = watchEvents.filter { $0.filmKey == filmKey }
        let event = WatchEvent(
            editionID: editionID,
            filmKey: filmKey,
            sourceType: source,
            ratingOutOfFive: rating,
            notes: notes,
            rewatchNumber: existingWatches.count + 1
        )
        watchEvents.append(event)

        if let id = editionID, let idx = editions.firstIndex(where: { $0.id == id }) {
            editions[idx].timesWatched += 1
            editions[idx].lastWatchedDate = Date()
            if editions[idx].watchStatus == .unwatched {
                editions[idx].watchStatus = .watchedThisEdition
            }
            if editions[idx].openWatchStatus == .openNotWatched {
                editions[idx].openWatchStatus = .openWatched
            }
        }
        showToast("Watch logged", systemImage: "eye.fill")
    }

    // MARK: - CRUD: Transactions

    func addTransaction(_ transaction: Transaction) {
        transactions.append(transaction)
    }

    // MARK: - CRUD: Loans

    func loanEdition(editionID: UUID, to friend: String, dueDate: Date?) {
        var record = LoanRecord(editionID: editionID, friendName: friend, dueDate: dueDate)
        loanRecords.append(record)

        if let idx = editions.firstIndex(where: { $0.id == editionID }) {
            editions[idx].isLoanedOut = true
            editions[idx].loanedTo = friend
            editions[idx].loanedDate = Date()
            editions[idx].dueDate = dueDate
        }
        showToast("Loaned to \(friend)", systemImage: "person.2.fill")
    }

    func returnLoan(recordID: UUID) {
        guard let idx = loanRecords.firstIndex(where: { $0.id == recordID }) else { return }
        let editionID = loanRecords[idx].editionID
        loanRecords[idx].returnedDate = Date()

        if let eidx = editions.firstIndex(where: { $0.id == editionID }) {
            editions[eidx].isLoanedOut = false
            editions[eidx].loanedTo = nil
            editions[eidx].loanedDate = nil
            editions[eidx].dueDate = nil
        }
        showToast("Loan returned", systemImage: "checkmark.circle.fill")
    }

    // MARK: - CRUD: Storage Locations

    func addLocation(_ location: StorageLocation) {
        storageLocations.append(location)
    }

    func updateLocation(_ location: StorageLocation) {
        guard let idx = storageLocations.firstIndex(where: { $0.id == location.id }) else { return }
        storageLocations[idx] = location
    }

    func deleteLocation(id: UUID) {
        storageLocations.removeAll { $0.id == id }
        // Clear location from any editions pointing to it
        for idx in editions.indices where editions[idx].storageLocationID == id {
            editions[idx].storageLocationID = nil
        }
    }

    // MARK: - Bulk Operations

    func bulkMarkWatched(ids: Set<UUID>) {
        for id in ids {
            guard let idx = editions.firstIndex(where: { $0.id == id }) else { continue }
            editions[idx].watchStatus = .watchedThisEdition
            editions[idx].openWatchStatus = .openWatched
        }
    }

    func bulkMarkUnwatched(ids: Set<UUID>) {
        for id in ids {
            guard let idx = editions.firstIndex(where: { $0.id == id }) else { continue }
            editions[idx].watchStatus = .unwatched
        }
    }

    func bulkSetLocation(ids: Set<UUID>, locationID: UUID?) {
        for id in ids {
            guard let idx = editions.firstIndex(where: { $0.id == id }) else { continue }
            editions[idx].storageLocationID = locationID
        }
    }

    func bulkAddTag(ids: Set<UUID>, tag: String) {
        for id in ids {
            guard let idx = editions.firstIndex(where: { $0.id == id }) else { continue }
            if !editions[idx].customTags.contains(tag) {
                editions[idx].customTags.append(tag)
            }
        }
    }

    func bulkRemoveTag(ids: Set<UUID>, tag: String) {
        for id in ids {
            guard let idx = editions.firstIndex(where: { $0.id == id }) else { continue }
            editions[idx].customTags.removeAll { $0 == tag }
        }
    }

    func bulkSetCondition(ids: Set<UUID>, condition: ItemCondition) {
        for id in ids {
            guard let idx = editions.firstIndex(where: { $0.id == id }) else { continue }
            editions[idx].condition = condition
        }
    }

    func bulkSetUrgency(ids: Set<UUID>, urgency: PurchaseUrgency) {
        for id in ids {
            guard let idx = editions.firstIndex(where: { $0.id == id }) else { continue }
            editions[idx].purchaseUrgency = urgency
        }
    }

    // MARK: - Smart Collections

    func editions(for kind: SmartCollectionKind) -> [MovieEdition] {
        switch kind {
        case .blindBuysUnwatched:
            return editions.filter { $0.isBlindBuy && $0.watchStatus == .unwatched && $0.collectionStatus == .owned }
        case .upgradesNeeded:
            return editions.filter(\.isUpgradeCandidate)
        case .loanedOut:
            return editions.filter(\.isLoanedOut)
        case .wishlistUnderTarget:
            return editions.filter { $0.collectionStatus == .wishlist && $0.underTargetPrice }
        case .duplicateCandidates:
            let filmCounts = Dictionary(grouping: editions.filter { $0.collectionStatus == .owned }, by: \.filmKey)
            let duplicateKeys = filmCounts.filter { $0.value.count > 1 }.keys
            return editions.filter { duplicateKeys.contains($0.filmKey) && $0.collectionStatus == .owned }
        case .mostValuableUnwatched:
            return editions
                .filter { $0.collectionStatus == .owned && $0.watchStatus == .unwatched }
                .sorted { ($0.effectiveValue ?? 0) > ($1.effectiveValue ?? 0) }
        case .sealedLongTerm:
            return editions.filter(\.sealedLongTerm)
        case .premiumSpecs:
            return editions.filter { $0.hasPremiumSpecs && $0.collectionStatus == .owned }
        case .buyNowCandidates:
            return editions.filter { $0.collectionStatus == .wishlist && $0.buyRecommendation == .buyNow }
        case .highRiskWishlist:
            return editions.filter { $0.collectionStatus == .wishlist && $0.oopRiskLevel >= .high }
        case .recentlyAcquired:
            let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
            return editions.filter {
                $0.collectionStatus == .owned &&
                ($0.acquiredDate ?? $0.dateCreated) > thirtyDaysAgo
            }
        case .topRated:
            let ratedFilmKeys = Dictionary(grouping: watchEvents.filter { $0.ratingOutOfFive != nil }, by: \.filmKey)
            return editions.filter { ed in
                guard let events = ratedFilmKeys[ed.filmKey] else { return false }
                let avg = Double(events.compactMap(\.ratingOutOfFive).reduce(0, +)) / Double(events.count)
                return avg >= 4.0
            }
        }
    }

    // MARK: - Film Groupings

    var filmGroups: [String: [MovieEdition]] {
        Dictionary(grouping: editions.filter { $0.collectionStatus == .owned }, by: \.filmKey)
    }

    // MARK: - Barcode

    func addToBarodeHistory(_ barcode: String) {
        if !barcodeHistory.contains(barcode) {
            barcodeHistory.insert(barcode, at: 0)
            if barcodeHistory.count > 500 { barcodeHistory = Array(barcodeHistory.prefix(500)) }
        }
    }

    // MARK: - Toast

    func showToast(_ message: String, systemImage: String = "checkmark.circle.fill") {
        toastMessage = message
        toastSystemImage = systemImage
        Task {
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            toastMessage = nil
            toastSystemImage = nil
        }
    }

    // MARK: - Sample Data

    func loadSampleData() {
        editions = [.sampleOwned, .sampleWishlist, .sampleSealed]
        orders = [.sample]
        storageLocations = [
            StorageLocation(name: "Main Shelf", room: "Living Room", shelf: "A"),
            StorageLocation(name: "Backlog Bin", room: "Office", bin: "B1")
        ]
    }

    func resetToSampleData() {
        Task {
            try? await persistence.deleteAllData()
        }
        loadSampleData()
        showToast("Sample data loaded", systemImage: "arrow.counterclockwise")
    }
}

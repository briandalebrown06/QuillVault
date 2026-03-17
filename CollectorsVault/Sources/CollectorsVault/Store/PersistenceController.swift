import Foundation

// MARK: - Vault Snapshot

/// Full serializable state of the vault — used for backup/restore.
struct VaultSnapshot: Codable {
    var schemaVersion: Int = 1
    var exportedAt: Date = Date()
    var editions: [MovieEdition] = []
    var orders: [OrderItem] = []
    var watchEvents: [WatchEvent] = []
    var transactions: [Transaction] = []
    var storageLocations: [StorageLocation] = []
    var loanRecords: [LoanRecord] = []
    var dashboardConfig: DashboardConfig = DashboardConfig()
    var savedFilters: [SavedAdvancedFilter] = []
    var savedReports: [SavedAnalyticsReport] = []
    var barcodeHistory: [String] = []
}

// MARK: - PersistenceController

/// File-system–backed JSON persistence.
///
/// Stores vault data as individual JSON files in the app's Application Support
/// directory, not in UserDefaults. This keeps UserDefaults lean and avoids
/// encoding/decoding large arrays at launch.
///
/// Files are loaded lazily on first access and written on background queues
/// to avoid blocking the main thread.
actor PersistenceController {

    // MARK: - File Paths

    private let appSupportURL: URL = {
        let urls = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        let base = urls[0].appendingPathComponent("CollectorsVault", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base
    }()

    private func url(for filename: String) -> URL {
        appSupportURL.appendingPathComponent(filename)
    }

    // MARK: - Encoder / Decoder

    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return e
    }()

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    // MARK: - Generic Load / Save

    private func load<T: Decodable>(_ type: T.Type, from filename: String) throws -> T? {
        let fileURL = url(for: filename)
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        let data = try Data(contentsOf: fileURL)
        return try decoder.decode(T.self, from: data)
    }

    private func save<T: Encodable>(_ value: T, to filename: String) throws {
        let data = try encoder.encode(value)
        try data.write(to: url(for: filename), options: [.atomic])
    }

    // MARK: - Collection-Specific Operations

    func loadEditions() throws -> [MovieEdition] {
        try load([MovieEdition].self, from: "editions.json") ?? []
    }

    func saveEditions(_ editions: [MovieEdition]) throws {
        try save(editions, to: "editions.json")
    }

    func loadOrders() throws -> [OrderItem] {
        try load([OrderItem].self, from: "orders.json") ?? []
    }

    func saveOrders(_ orders: [OrderItem]) throws {
        try save(orders, to: "orders.json")
    }

    func loadWatchEvents() throws -> [WatchEvent] {
        try load([WatchEvent].self, from: "watchEvents.json") ?? []
    }

    func saveWatchEvents(_ events: [WatchEvent]) throws {
        try save(events, to: "watchEvents.json")
    }

    func loadTransactions() throws -> [Transaction] {
        try load([Transaction].self, from: "transactions.json") ?? []
    }

    func saveTransactions(_ transactions: [Transaction]) throws {
        try save(transactions, to: "transactions.json")
    }

    func loadStorageLocations() throws -> [StorageLocation] {
        try load([StorageLocation].self, from: "locations.json") ?? []
    }

    func saveStorageLocations(_ locations: [StorageLocation]) throws {
        try save(locations, to: "locations.json")
    }

    func loadLoanRecords() throws -> [LoanRecord] {
        try load([LoanRecord].self, from: "loans.json") ?? []
    }

    func saveLoanRecords(_ records: [LoanRecord]) throws {
        try save(records, to: "loans.json")
    }

    func loadDashboardConfig() throws -> DashboardConfig {
        try load(DashboardConfig.self, from: "dashboardConfig.json") ?? DashboardConfig()
    }

    func saveDashboardConfig(_ config: DashboardConfig) throws {
        try save(config, to: "dashboardConfig.json")
    }

    func loadSavedFilters() throws -> [SavedAdvancedFilter] {
        try load([SavedAdvancedFilter].self, from: "savedFilters.json") ?? []
    }

    func saveSavedFilters(_ filters: [SavedAdvancedFilter]) throws {
        try save(filters, to: "savedFilters.json")
    }

    func loadSavedReports() throws -> [SavedAnalyticsReport] {
        try load([SavedAnalyticsReport].self, from: "savedReports.json") ?? []
    }

    func saveSavedReports(_ reports: [SavedAnalyticsReport]) throws {
        try save(reports, to: "savedReports.json")
    }

    func loadBarcodeHistory() throws -> [String] {
        try load([String].self, from: "barcodeHistory.json") ?? []
    }

    func saveBarcodeHistory(_ history: [String]) throws {
        try save(history, to: "barcodeHistory.json")
    }

    // MARK: - Backup / Restore

    func exportFullBackup() throws -> Data {
        let snapshot = VaultSnapshot(
            editions: (try? loadEditions()) ?? [],
            orders: (try? loadOrders()) ?? [],
            watchEvents: (try? loadWatchEvents()) ?? [],
            transactions: (try? loadTransactions()) ?? [],
            storageLocations: (try? loadStorageLocations()) ?? [],
            loanRecords: (try? loadLoanRecords()) ?? [],
            dashboardConfig: (try? loadDashboardConfig()) ?? DashboardConfig(),
            savedFilters: (try? loadSavedFilters()) ?? [],
            savedReports: (try? loadSavedReports()) ?? [],
            barcodeHistory: (try? loadBarcodeHistory()) ?? []
        )
        return try encoder.encode(snapshot)
    }

    func importFullBackup(_ data: Data, duplicateMode: ImportDuplicateMode) throws -> VaultSnapshot {
        let snapshot = try decoder.decode(VaultSnapshot.self, from: data)
        try saveEditions(snapshot.editions)
        try saveOrders(snapshot.orders)
        try saveWatchEvents(snapshot.watchEvents)
        try saveTransactions(snapshot.transactions)
        try saveStorageLocations(snapshot.storageLocations)
        try saveLoanRecords(snapshot.loanRecords)
        try saveDashboardConfig(snapshot.dashboardConfig)
        try saveSavedFilters(snapshot.savedFilters)
        try saveSavedReports(snapshot.savedReports)
        try saveBarcodeHistory(snapshot.barcodeHistory)
        return snapshot
    }

    // MARK: - Reset

    func deleteAllData() throws {
        let filenames = [
            "editions.json", "orders.json", "watchEvents.json",
            "transactions.json", "locations.json", "loans.json",
            "dashboardConfig.json", "savedFilters.json", "savedReports.json",
            "barcodeHistory.json"
        ]
        for filename in filenames {
            let fileURL = url(for: filename)
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try FileManager.default.removeItem(at: fileURL)
            }
        }
    }
}

// MARK: - Import Duplicate Mode

enum ImportDuplicateMode: String, Codable, CaseIterable, Identifiable {
    case skipDuplicates = "Skip Duplicates"
    case addAnyway = "Add Anyway"
    case replaceMatches = "Replace Matches"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

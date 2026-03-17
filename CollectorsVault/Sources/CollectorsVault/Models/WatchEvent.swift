import Foundation

/// A single viewing event tied to a film or specific edition.
/// Multiple WatchEvents per film/edition are supported.
struct WatchEvent: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    /// The edition this watch is linked to, if known.
    var editionID: UUID?
    /// Normalized film key — groups watches of the same film across editions.
    var filmKey: String
    var watchedOn: Date = Date()
    var sourceType: WatchSourceType = .physicalDisc
    /// 1–5 star rating.
    var ratingOutOfFive: Int?
    var notes: String?
    /// Increments for rewatches (1 = first watch, 2 = first rewatch, etc.)
    var rewatchNumber: Int = 1

    // MARK: - Computed

    var isRewatch: Bool { rewatchNumber > 1 }

    var formattedDate: String {
        watchedOn.formatted(.dateTime.month(.abbreviated).day().year())
    }

    var ratingStars: String? {
        guard let r = ratingOutOfFive else { return nil }
        return String(repeating: "★", count: r) + String(repeating: "☆", count: 5 - r)
    }
}

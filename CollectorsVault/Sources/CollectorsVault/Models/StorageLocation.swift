import Foundation

/// Represents a real-world physical storage location
/// (shelf, bin, room, box) where discs live.
struct StorageLocation: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var room: String?
    var shelf: String?
    var bin: String?
    var notes: String?
    var accentHex: String?
    var dateCreated: Date = Date()
    var dateModified: Date = Date()

    // MARK: - Display

    var displayTitle: String { name }

    var fullAddress: String {
        var parts: [String] = []
        if let r = room { parts.append(r) }
        if let s = shelf { parts.append(s) }
        if let b = bin { parts.append(b) }
        return parts.isEmpty ? name : "\(name) · \(parts.joined(separator: " / "))"
    }
}

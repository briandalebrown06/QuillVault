import Foundation

/// A record of a disc loaned to a friend.
struct LoanRecord: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var editionID: UUID
    var friendName: String
    var dateLoaned: Date = Date()
    var dueDate: Date?
    var returnedDate: Date?
    var notes: String?

    // MARK: - Computed

    var isReturned: Bool { returnedDate != nil }

    var isOverdue: Bool {
        guard !isReturned, let due = dueDate else { return false }
        return Date() > due
    }

    var daysOverdue: Int? {
        guard isOverdue, let due = dueDate else { return nil }
        let diff = Calendar.current.dateComponents([.day], from: due, to: Date())
        return diff.day
    }

    var formattedLoanDate: String {
        dateLoaned.formatted(.dateTime.month(.abbreviated).day().year())
    }

    var formattedDueDate: String? {
        dueDate?.formatted(.dateTime.month(.abbreviated).day().year())
    }
}

import Foundation
import UserNotifications

// MARK: - ReminderService

/// Schedules local notifications for:
///   - Preorder release dates
///   - Preorder charge dates
///   - Loan due dates
actor ReminderService {

    // MARK: - Authorization

    func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    func isAuthorized() async -> Bool {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus == .authorized
    }

    // MARK: - Order Reminders

    func scheduleReleaseReminder(for order: OrderItem) async {
        guard let releaseDate = order.releaseDate else { return }
        let reminderDate = Calendar.current.date(byAdding: .day, value: -1, to: releaseDate) ?? releaseDate

        let content = UNMutableNotificationContent()
        content.title = "Releasing Tomorrow"
        content.body = "\(order.displayTitle) releases tomorrow from \(order.retailer)."
        content.sound = .default
        content.userInfo = ["orderID": order.id.uuidString]

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: "release-\(order.id.uuidString)",
            content: content,
            trigger: trigger
        )

        try? await UNUserNotificationCenter.current().add(request)
    }

    func scheduleChargeReminder(for order: OrderItem) async {
        guard let chargeDate = order.estimatedChargeDate else { return }
        let reminderDate = Calendar.current.date(byAdding: .day, value: -3, to: chargeDate) ?? chargeDate

        let content = UNMutableNotificationContent()
        content.title = "Preorder Charging Soon"
        content.body = "\(order.displayTitle) is estimated to charge in 3 days — $\(String(format: "%.2f", order.totalCost))."
        content.sound = .default
        content.userInfo = ["orderID": order.id.uuidString]

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: "charge-\(order.id.uuidString)",
            content: content,
            trigger: trigger
        )

        try? await UNUserNotificationCenter.current().add(request)
    }

    func cancelOrderReminders(for orderID: UUID) async {
        let ids = ["release-\(orderID.uuidString)", "charge-\(orderID.uuidString)"]
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    // MARK: - Loan Reminders

    func scheduleLoanDueReminder(for loan: LoanRecord, editionTitle: String) async {
        guard let dueDate = loan.dueDate else { return }
        let reminderDate = Calendar.current.date(byAdding: .day, value: -2, to: dueDate) ?? dueDate

        let content = UNMutableNotificationContent()
        content.title = "Loan Due Soon"
        content.body = "\(editionTitle) loaned to \(loan.friendName) is due back in 2 days."
        content.sound = .default
        content.userInfo = ["loanID": loan.id.uuidString]

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: "loan-\(loan.id.uuidString)",
            content: content,
            trigger: trigger
        )

        try? await UNUserNotificationCenter.current().add(request)
    }

    func cancelLoanReminder(for loanID: UUID) async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["loan-\(loanID.uuidString)"]
        )
    }

    // MARK: - Pending Requests

    func pendingRequests() async -> [UNNotificationRequest] {
        await UNUserNotificationCenter.current().pendingNotificationRequests()
    }
}

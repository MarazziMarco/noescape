import Foundation
import UserNotifications

protocol NotificationServicing: Sendable {
    func requestAuthorization() async -> Bool
    func scheduleDailyReminders() async
    func cancelAll() async
}

struct NotificationService: NotificationServicing {
    func requestAuthorization() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func scheduleDailyReminders() async {
        // Full schedule (08:00 / 18:00) implemented in S8.
    }

    func cancelAll() async {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}

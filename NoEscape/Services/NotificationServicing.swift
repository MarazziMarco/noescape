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
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["daily.morning", "daily.evening"])
        let reminders: [(id: String, hour: Int, minute: Int, body: String)] = [
            ("daily.morning", 8, 0, "Today's mission is waiting."),
            ("daily.evening", 18, 0, "Complete your tasks to unlock your apps.")
        ]
        for r in reminders {
            let content = UNMutableNotificationContent()
            content.title = "NoEscape"
            content.body = r.body
            content.sound = .default
            var comps = DateComponents()
            comps.hour = r.hour
            comps.minute = r.minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let request = UNNotificationRequest(identifier: r.id, content: content, trigger: trigger)
            try? await center.add(request)
        }
    }

    func cancelAll() async {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}

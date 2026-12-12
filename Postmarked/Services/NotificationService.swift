import Foundation
import UserNotifications

struct NotificationService {
    static func scheduleNotification(id: UUID, unlockAt: Date) async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            let status = await center.notificationSettings().authorizationStatus
            switch status {
            case .notDetermined:
                guard try await center.requestAuthorization(options: [.alert, .sound]) else {
                    return false
                }
            case .authorized, .provisional, .ephemeral:
                break
            default:
                return false
            }

            guard unlockAt > Date() else { return false }

            let content = UNMutableNotificationContent()
            content.title = "A letter is ready to open"
            content.body = "Open Postmarked to read a letter from your past."
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(
                dateMatching: triggerComponents(for: unlockAt),
                repeats: false
            )
            let request = UNNotificationRequest(identifier: id.uuidString, content: content, trigger: trigger)
            try await center.add(request)
            return true
        } catch {
            return false
        }
    }

    static func triggerComponents(for date: Date) -> DateComponents {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        var components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        components.calendar = calendar
        components.timeZone = .gmt
        return components
    }

    static func cancelNotification(id: UUID) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id.uuidString])
        center.removeDeliveredNotifications(withIdentifiers: [id.uuidString])
    }
}

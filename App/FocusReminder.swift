import Foundation
import UserNotifications

/// The system delivers this reminder; no background execution is requested.
@MainActor
enum FocusReminder {
    private static let identifier = "barapause.focus.finished"
    private static var previous: Task<Void, Never>?

    static func update(end: Double, enabled: Bool, language: String, requestPermission: Bool = false) {
        let predecessor = previous
        previous = Task {
            await predecessor?.value
            let center = UNUserNotificationCenter.current()
            center.removePendingNotificationRequests(withIdentifiers: [identifier])
            center.removeDeliveredNotifications(withIdentifiers: [identifier])
            guard enabled, end.isFinite, end > Date().timeIntervalSince1970 else {
                // Opting in while idle still lets the system show its consent prompt.
                if enabled && requestPermission { _ = try? await center.requestAuthorization(options: [.alert, .sound]) }
                return
            }
            if requestPermission {
                _ = try? await center.requestAuthorization(options: [.alert, .sound])
            }
            let authorization = await center.notificationSettings().authorizationStatus
            guard authorization == .authorized || authorization == .provisional || authorization == .ephemeral else { return }
            let remaining = end - Date().timeIntervalSince1970
            guard remaining > 0 else { return }
            let content = UNMutableNotificationContent()
            content.title = "BaraPause"
            content.body = TextKey.label("focusFinished", lang: language)
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, remaining), repeats: false)
            try? await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
        }
    }
}

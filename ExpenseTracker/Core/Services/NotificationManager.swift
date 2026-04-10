import UserNotifications
import Foundation

final class NotificationManager {

    // MARK: - Singleton
    static let shared = NotificationManager()
    private init() {}

    // MARK: - Permission
    /// Call once at app launch.
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) { granted, error in
            if let error {
                print("🔔 Notification permission error: \(error.localizedDescription)")
            } else {
                print("🔔 Notification permission granted: \(granted)")
            }
        }
    }

    // MARK: - Send transaction saved notification
    /// Arabic confirmation: "تم تسجيل عملية: 53.99 ريال - Albaik"
    func sendTransactionSaved(amount: Double, merchant: String) {
        let content       = UNMutableNotificationContent()
        content.title     = "💳 تم تسجيل المعاملة"
        content.body      = buildBody(amount: amount, merchant: merchant)
        content.sound     = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,   // unique — never overwrite each other
            content: content,
            trigger: nil                     // fire immediately
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("🔔 Failed to send notification: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Private
    private func buildBody(amount: Double, merchant: String) -> String {
        "تم تسجيل عملية: \(String(format: "%.2f", amount)) ريال - \(merchant)"
    }
}

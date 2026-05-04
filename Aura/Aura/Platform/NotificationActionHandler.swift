import UIKit
import UserNotifications

/// Receives notification interactions (Taken / Snooze / Dismiss) and routes
/// them into the appropriate stores. Mounted as the `delegate` on the shared
/// notification center at app launch.
@MainActor
final class NotificationActionHandler: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationActionHandler()

    /// Stores are wired in from `AuraApp` once the @State properties exist.
    var medicationStore: MedicationStore?

    /// Show banner + play sound even when the app is foregrounded.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .list])
    }

    /// Handle taps + action buttons.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        defer { completionHandler() }

        let userInfo = response.notification.request.content.userInfo
        guard let idString = userInfo["reminderId"] as? String,
              let id = UUID(uuidString: idString) else { return }

        switch response.actionIdentifier {
        case NotificationService.ActionId.taken:
            // Phase 4 will write a DoseEvent(.taken) to the medication repo.
            // For now we just acknowledge the action.
            break
        case NotificationService.ActionId.snooze:
            if let med = medicationStore?.reminders.first(where: { $0.id == id }) {
                Task { await NotificationService.shared.snooze(med) }
            }
        case NotificationService.ActionId.dismiss,
             UNNotificationDismissActionIdentifier:
            break
        case UNNotificationDefaultActionIdentifier:
            // Tap on body — open Medications tab. Wired up in Phase 5 polish.
            break
        default:
            break
        }
    }
}

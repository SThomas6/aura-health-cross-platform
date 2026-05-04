import Foundation
import UserNotifications

/// iOS replacement for the Android `MedicationReminderScheduler` /
/// `MedicationReminderReceiver` chain. Schedules `UNCalendarNotificationTrigger`s
/// for each enabled `MedicationReminder`, and surfaces "Taken" / "Snooze 15m" /
/// "Dismiss" actions so the user can act without opening the app.
///
/// Identifiers are deterministic per reminder + frequency case so re-scheduling
/// after edits cleanly replaces previous requests.
@MainActor
final class NotificationService {
    static let shared = NotificationService()

    // MARK: - Categories / actions

    private let categoryIdentifier = "MEDICATION_REMINDER"

    enum ActionId {
        static let taken = "MEDICATION_TAKEN"
        static let snooze = "MEDICATION_SNOOZE_15"
        static let dismiss = "MEDICATION_DISMISS"
    }

    /// Call once on app launch.
    func registerCategories() {
        let taken = UNNotificationAction(
            identifier: ActionId.taken,
            title: "Taken",
            options: [.foreground]
        )
        let snooze = UNNotificationAction(
            identifier: ActionId.snooze,
            title: "Snooze 15 min",
            options: []
        )
        let dismiss = UNNotificationAction(
            identifier: ActionId.dismiss,
            title: "Dismiss",
            options: [.destructive]
        )
        let category = UNNotificationCategory(
            identifier: categoryIdentifier,
            actions: [taken, snooze, dismiss],
            intentIdentifiers: [],
            options: []
        )
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    // MARK: - Authorization

    /// Idempotent — safe to call repeatedly.
    @discardableResult
    func requestAuthorizationIfNeeded() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        case .notDetermined:
            let granted = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
            return granted
        @unknown default:
            return false
        }
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    // MARK: - Scheduling

    /// Cancels any prior schedule for this reminder and registers a new one
    /// for each fire-time (multiple for weekly, one each for daily/one-off).
    /// Disabled or globally-paused reminders are not scheduled.
    func reschedule(_ reminder: MedicationReminder, globallyEnabled: Bool = true) async {
        await cancel(reminderId: reminder.id)
        guard reminder.enabled, globallyEnabled else { return }

        let granted = await requestAuthorizationIfNeeded()
        guard granted else { return }

        let center = UNUserNotificationCenter.current()
        let content = makeContent(reminder)

        switch reminder.frequency {
        case .daily:
            var components = DateComponents()
            components.hour = reminder.timeOfDayMinutes / 60
            components.minute = reminder.timeOfDayMinutes % 60
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(
                identifier: identifier(for: reminder, suffix: "daily"),
                content: content,
                trigger: trigger
            )
            try? await center.add(request)

        case .weekly(let days):
            for day in days {
                var components = DateComponents()
                components.weekday = ((day % 7) + 1)   // Convert ISO Mon=1..Sun=7 → Apple Sun=1..Sat=7
                components.hour = reminder.timeOfDayMinutes / 60
                components.minute = reminder.timeOfDayMinutes % 60
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
                let request = UNNotificationRequest(
                    identifier: identifier(for: reminder, suffix: "weekday-\(day)"),
                    content: content,
                    trigger: trigger
                )
                try? await center.add(request)
            }

        case .oneOff(let date):
            guard date > Date() else { return }
            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: date
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: identifier(for: reminder, suffix: "one-off"),
                content: content,
                trigger: trigger
            )
            try? await center.add(request)
        }
    }

    /// Re-registers every currently enabled reminder. Call on app launch
    /// after a fresh install or device reboot — this is the iOS equivalent
    /// of Android's `BootCompletedReceiver` rearming alarms.
    func rescheduleAll(_ reminders: [MedicationReminder], globallyEnabled: Bool) async {
        // Wipe all existing pending requests we've registered so editing
        // a reminder name (which doesn't change ID) still updates the
        // notification body cleanly.
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let toCancel = pending
            .map(\.identifier)
            .filter { $0.hasPrefix(identifierPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: toCancel)

        for reminder in reminders {
            await reschedule(reminder, globallyEnabled: globallyEnabled)
        }
    }

    /// Cancels every pending notification belonging to this reminder.
    /// Awaits the pending-fetch + remove so callers (notably `reschedule`)
    /// can safely add new notifications immediately afterwards without a
    /// race that wipes the new ones.
    func cancel(reminderId: UUID) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let prefix = identifierPrefix + reminderId.uuidString
        let ids = pending.map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    /// One-shot reminder fired 15 minutes from now (for the "Snooze" action).
    func snooze(_ reminder: MedicationReminder) async {
        let granted = await requestAuthorizationIfNeeded()
        guard granted else { return }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 15 * 60, repeats: false)
        let content = makeContent(reminder)
        let request = UNNotificationRequest(
            identifier: identifier(for: reminder, suffix: "snooze-\(UUID().uuidString)"),
            content: content,
            trigger: trigger
        )
        try? await UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Helpers

    private let identifierPrefix = "aura.medication."

    private func identifier(for reminder: MedicationReminder, suffix: String) -> String {
        identifierPrefix + reminder.id.uuidString + "." + suffix
    }

    private func makeContent(_ reminder: MedicationReminder) -> UNNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = reminder.name
        content.body = reminder.dosage.isEmpty
            ? "Time for your medication."
            : "Time for your \(reminder.dosage)."
        content.sound = .default
        content.categoryIdentifier = categoryIdentifier
        content.userInfo = [
            "reminderId": reminder.id.uuidString,
            "name": reminder.name
        ]
        content.threadIdentifier = "medication-\(reminder.id.uuidString)"
        return content
    }
}

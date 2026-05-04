import SwiftUI

/// Tracks app-lock state. Backed by the user's preference (persisted to
/// `UserDefaults`) and Face ID via `BiometricService`. The `suppressNextRelock`
/// hook is for share-sheet / photo-picker / camera flows, which would
/// otherwise re-trigger the lock when returning to the app.
@Observable
final class AppLockController {
    /// Persisted toggle reflecting the Settings switch.
    var lockEnabled: Bool {
        didSet { UserDefaults.standard.set(lockEnabled, forKey: enabledKey) }
    }

    /// Transient state — true while the lock screen is up.
    var isLocked: Bool = false

    private var suppressionCount = 0
    private let enabledKey = "aura.lock.enabled"

    init() {
        self.lockEnabled = UserDefaults.standard.bool(forKey: enabledKey)
        // Lock immediately on app start if the user previously enabled it.
        self.isLocked = self.lockEnabled
    }

    /// Called when the app moves to background or when the user explicitly
    /// signs out. No-op when the user has lock disabled or when we've been
    /// asked to suppress (e.g. returning from PHPicker).
    func lock() {
        guard lockEnabled else { return }
        if suppressionCount > 0 {
            suppressionCount -= 1
            return
        }
        isLocked = true
    }

    func unlock() {
        isLocked = false
    }

    /// Skip the next would-be relock — pair with sheet presentations that
    /// take over the iOS process briefly (camera, photo picker, share sheet).
    func suppressNextRelock() {
        suppressionCount += 1
    }
}

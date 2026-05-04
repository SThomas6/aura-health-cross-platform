import Foundation
import LocalAuthentication

/// Wraps `LAContext` for one-shot Face ID / Touch ID / device-passcode
/// authentication. iOS-side replacement for Android's `BiometricPrompt`.
@MainActor
final class BiometricService {
    static let shared = BiometricService()

    enum Availability {
        case available
        case noneEnrolled
        case unavailable
    }

    /// Inspect device + passcode + biometric state. Reports
    /// "available" only when Face ID / Touch ID hardware is enrolled — even
    /// though the auth call also accepts passcode as a fallback, we want the
    /// Settings toggle to refuse to enable when no biometrics are set up.
    func availability() -> Availability {
        let ctx = LAContext()
        var error: NSError?
        if ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            return .available
        }
        if let code = error.flatMap({ LAError.Code(rawValue: $0.code) }) {
            switch code {
            case .biometryNotEnrolled, .passcodeNotSet:
                return .noneEnrolled
            default:
                return .unavailable
            }
        }
        return .unavailable
    }

    /// Prompts the user. Tries **Face ID / Touch ID first**, then offers
    /// **passcode** as a fallback if biometrics fail or are unavailable.
    /// Matches Android's `BIOMETRIC_STRONG | DEVICE_CREDENTIAL` semantics.
    ///
    /// To test Face ID on the simulator: enroll a fake one once via
    /// **Features → Face ID → Enrolled**, then while the prompt is up use
    /// **Features → Face ID → Matching Face**. Without enrollment the
    /// simulator silently skips to the passcode pane (which still works).
    func authenticate(reason: String) async -> Bool {
        let ctx = LAContext()
        ctx.localizedFallbackTitle = "Use Passcode"
        do {
            return try await ctx.evaluatePolicy(.deviceOwnerAuthentication,
                                                localizedReason: reason)
        } catch {
            return false
        }
    }
}

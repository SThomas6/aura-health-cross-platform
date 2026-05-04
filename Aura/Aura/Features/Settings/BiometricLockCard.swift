import SwiftUI
import LocalAuthentication

struct BiometricLockCard: View {
    @Binding var enabled: Bool

    private var availability: Availability {
        let ctx = LAContext()
        var err: NSError?
        if ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err) {
            return .available
        }
        if let code = err.flatMap({ LAError.Code(rawValue: $0.code) }) {
            switch code {
            case .biometryNotEnrolled, .passcodeNotSet: return .noneEnrolled
            default: return .unavailable
            }
        }
        return .unavailable
    }

    enum Availability { case available, noneEnrolled, unavailable }

    var body: some View {
        HStack(alignment: .top, spacing: AuraSpacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: AuraRadius.sm, style: .continuous)
                    .fill(AuraPalette.primary.opacity(0.18))
                Image(systemName: "faceid")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AuraPalette.primary)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text("Lock with Face ID")
                    .font(AuraType.headline)
                Text(subtitle)
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
            Spacer()
            Toggle("", isOn: $enabled)
                .labelsHidden()
                .tint(AuraPalette.primary)
                .disabled(availability != .available)
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
    }

    private var subtitle: String {
        if !enabled { return "Aura unlocks freely. Tap to require Face ID on launch." }
        switch availability {
        case .available: return "Active. Aura asks for Face ID on launch and after backgrounding."
        case .noneEnrolled: return "No Face ID enrolled — set it up in iOS Settings to enable this."
        case .unavailable: return "Biometric unlock isn't available on this device."
        }
    }
}

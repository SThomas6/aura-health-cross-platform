import SwiftUI

struct BiometricLockView: View {
    let onUnlock: () -> Void
    let onDisableLock: () -> Void

    @State private var errorText: String? = nil
    @State private var attempting: Bool = false
    @State private var hasAutoTriggered: Bool = false
    @State private var availability: BiometricService.Availability = .available

    var body: some View {
        ZStack {
            AuraPalette.background.ignoresSafeArea()
            VStack(spacing: AuraSpacing.lg) {
                Spacer()
                ZStack {
                    Circle().fill(AuraPalette.primaryContainer)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(AuraPalette.onPrimaryContainer)
                }
                .frame(width: 96, height: 96)

                VStack(spacing: 6) {
                    Text("Aura Health is locked")
                        .font(AuraType.title2)
                    Text(subtitle)
                        .font(AuraType.subheadline)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AuraSpacing.xl)
                }

                if availability == .available {
                    Button { Task { await attemptUnlock() } } label: {
                        HStack(spacing: 8) {
                            if attempting { ProgressView().tint(AuraPalette.onPrimary) }
                            Image(systemName: "faceid")
                            Text(attempting ? "Authenticating…" : "Unlock")
                        }
                        .font(AuraType.headline)
                        .frame(maxWidth: 220)
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AuraPalette.primary)
                    .disabled(attempting)
                } else {
                    // Escape hatch: if biometrics get removed from the device
                    // after the user enabled lock, give them a way out so they
                    // don't get permanently locked out of their own data.
                    Button {
                        onDisableLock()
                    } label: {
                        Text("Disable lock & continue")
                            .font(AuraType.headline)
                            .frame(maxWidth: 260)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AuraPalette.error)
                }

                if let errorText {
                    Text(errorText)
                        .font(AuraType.footnote)
                        .foregroundStyle(AuraPalette.error)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AuraSpacing.xl)
                }
                Spacer()
            }
        }
        .task {
            availability = BiometricService.shared.availability()
            // Auto-trigger Face ID exactly once per appearance, only if
            // biometrics are usable. The `hasAutoTriggered` guard avoids the
            // race where a user tap and the auto-trigger collide.
            if availability == .available, !hasAutoTriggered {
                hasAutoTriggered = true
                await attemptUnlock()
            }
        }
    }

    private var subtitle: String {
        switch availability {
        case .available:
            return "Use Face ID to unlock and view your health data."
        case .noneEnrolled:
            return "Face ID isn't set up on this device. Disable app lock to continue."
        case .unavailable:
            return "Biometric authentication isn't available. Disable app lock to continue."
        }
    }

    private func attemptUnlock() async {
        guard !attempting else { return }
        attempting = true
        defer { attempting = false }
        let ok = await BiometricService.shared.authenticate(
            reason: "Unlock Aura Health to view your data."
        )
        if ok {
            errorText = nil
            onUnlock()
        } else {
            errorText = "Authentication failed. Tap Unlock to try again."
        }
    }
}

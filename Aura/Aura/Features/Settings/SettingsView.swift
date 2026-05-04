import SwiftUI

struct SettingsView: View {
    @Environment(\.appLockController) private var lockController
    @Environment(\.medicationStore) private var medicationStore

    @AppStorage("aura.medicationsGloballyEnabled") private var medicationReminders = true
    @State private var theme: AppearanceCard.ThemeMode = .system
    @State private var lockToggleError: String? = nil

    private var biometricBinding: Binding<Bool> {
        Binding(
            get: { lockController.lockEnabled },
            set: { newValue in
                if newValue {
                    Task { await enableLock() }
                } else {
                    lockController.lockEnabled = false
                }
            }
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                AppearanceCard(mode: $theme)

                VStack(alignment: .leading, spacing: AuraSpacing.xs) {
                    BiometricLockCard(enabled: biometricBinding)
                    if let lockToggleError {
                        Text(lockToggleError)
                            .font(AuraType.caption)
                            .foregroundStyle(AuraPalette.error)
                            .padding(.horizontal, 4)
                    }
                }

                section(title: "Reminders") {
                    HStack {
                        ZStack {
                            RoundedRectangle(cornerRadius: AuraRadius.sm).fill(AuraPalette.tertiary.opacity(0.18))
                            Image(systemName: "bell.badge")
                                .foregroundStyle(AuraPalette.tertiary)
                        }
                        .frame(width: 40, height: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Medication reminders")
                                .font(AuraType.headline)
                            Text(medicationReminders
                                 ? "All your reminders fire as scheduled."
                                 : "All reminders are paused.")
                                .font(AuraType.footnote)
                                .foregroundStyle(AuraPalette.onSurfaceVariant)
                        }
                        Spacer()
                        Toggle("", isOn: $medicationReminders)
                            .labelsHidden()
                            .tint(AuraPalette.primary)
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
                    .onChange(of: medicationReminders) { _, newValue in
                        Task {
                            await NotificationService.shared.rescheduleAll(
                                medicationStore.reminders,
                                globallyEnabled: newValue
                            )
                        }
                    }
                }

                section(title: "Profile & data") {
                    VStack(spacing: 1) {
                        NavigationLink {
                            DemographicProfileView()
                        } label: {
                            IconTileRow(symbol: "person.text.rectangle",
                                        title: "Demographic profile",
                                        subtitle: "Age range and biological sex")
                        }
                        .buttonStyle(.plain)

                        Divider().padding(.leading, 76)

                        NavigationLink {
                            HealthDataSettingsView()
                        } label: {
                            IconTileRow(symbol: "heart.text.square",
                                        title: "Apple Health",
                                        subtitle: "Choose what the AI sees",
                                        tint: AuraPalette.tertiary)
                        }
                        .buttonStyle(.plain)

                        Divider().padding(.leading, 76)

                        NavigationLink {
                            HealthConditionsView()
                        } label: {
                            IconTileRow(symbol: "cross.case",
                                        title: "Health conditions",
                                        subtitle: "Pre-existing context for the AI",
                                        tint: AuraPalette.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                            .fill(AuraPalette.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                            .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 0.5)
                    )
                }
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func section<Content: View>(title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text(title)
                .font(AuraType.title3)
                .foregroundStyle(AuraPalette.onBackground)
            content()
        }
    }

    private func enableLock() async {
        // Confirm the user can pass biometric auth before flipping the switch.
        let ok = await BiometricService.shared.authenticate(
            reason: "Confirm Face ID before enabling app lock."
        )
        if ok {
            lockToggleError = nil
            lockController.lockEnabled = true
        } else {
            lockToggleError = "We couldn't verify Face ID. Lock not enabled."
        }
    }
}

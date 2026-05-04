import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void

    @State private var step = 0
    @State private var notificationsGranted = false
    @State private var locationGranted = false
    @State private var healthGranted = false
    @State private var conditionDraft = ""
    @State private var conditions: [String] = []

    private let stepCount = 6

    var body: some View {
        ZStack {
            AuraPalette.background.ignoresSafeArea()
            VStack(spacing: AuraSpacing.lg) {
                StepIndicator(total: stepCount, current: step)
                    .padding(.horizontal, AuraSpacing.lg)
                    .padding(.top, AuraSpacing.lg)

                TabView(selection: $step) {
                    welcomeStep.tag(0)
                    permissionStep(
                        symbol: "bell.badge",
                        title: "Get reminded",
                        body: "Notifications keep your medication reminders firing on time.",
                        granted: $notificationsGranted
                    ).tag(1)
                    permissionStep(
                        symbol: "location.fill",
                        title: "Spot environmental triggers",
                        body: "Aura captures location, weather and AQI when you log a symptom — only at the moment of save.",
                        granted: $locationGranted
                    ).tag(2)
                    permissionStep(
                        symbol: "heart.fill",
                        title: "Apple Health metrics",
                        body: "Reading sleep, steps and heart rate makes the AI's correlations meaningful.",
                        granted: $healthGranted
                    ).tag(3)
                    conditionsStep.tag(4)
                    readyStep.tag(5)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .indexViewStyle(.page(backgroundDisplayMode: .never))

                bottomBar
                    .padding(.horizontal, AuraSpacing.lg)
                    .padding(.bottom, AuraSpacing.xl)
            }
        }
    }

    // MARK: - Steps

    private var welcomeStep: some View {
        ZStack {
            HeroGradientBackground(variant: .brand)
            VStack(spacing: AuraSpacing.md) {
                ZStack {
                    Circle().fill(.white.opacity(0.18))
                    Image(systemName: "hand.wave.fill")
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: 96, height: 96)
                Text("Welcome to Aura")
                    .font(AuraType.title1)
                    .foregroundStyle(.white)
                Text("A private, AI-assisted record of how you actually feel — built to help you spot patterns and have better conversations with your doctor.")
                    .font(AuraType.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AuraSpacing.xl)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: AuraRadius.xl, style: .continuous))
        .padding()
    }

    private func permissionStep(symbol: String, title: String, body: String, granted: Binding<Bool>) -> some View {
        VStack(spacing: AuraSpacing.lg) {
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: AuraRadius.lg)
                    .fill(AuraPalette.primaryContainer)
                Image(systemName: symbol)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(AuraPalette.onPrimaryContainer)
            }
            .frame(width: 96, height: 96)
            Text(title).font(AuraType.title2)
            Text(body)
                .font(AuraType.subheadline)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AuraSpacing.xl)
            if granted.wrappedValue {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(AuraPalette.primary)
                    Text("Granted — you're all set")
                        .font(AuraType.subheadline)
                }
            } else {
                PillButton(symbol: nil, title: "Allow", style: .filled) {
                    granted.wrappedValue = true
                }
            }
            Spacer()
        }
        .padding(.horizontal, AuraSpacing.lg)
    }

    private var conditionsStep: some View {
        VStack(spacing: AuraSpacing.md) {
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: AuraRadius.lg)
                    .fill(AuraPalette.tertiaryContainer)
                Image(systemName: "cross.case.fill")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(AuraPalette.onTertiaryContainer)
            }
            .frame(width: 96, height: 96)
            Text("Tell us about you").font(AuraType.title2)
            Text("Add any pre-existing conditions so the AI factors them in. Skip this if you'd rather.")
                .font(AuraType.subheadline)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AuraSpacing.lg)
            HStack {
                TextField("e.g. Mild asthma", text: $conditionDraft)
                    .padding(AuraSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                            .fill(AuraPalette.surfaceVariant.opacity(0.45))
                    )
                Button {
                    let v = conditionDraft.trimmingCharacters(in: .whitespaces)
                    guard !v.isEmpty else { return }
                    conditions.append(v)
                    conditionDraft = ""
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(AuraPalette.primary)
                }
                .buttonStyle(.plain)
            }
            FlowLayout(spacing: 6) {
                ForEach(conditions, id: \.self) { c in
                    HStack(spacing: 4) {
                        Text(c)
                            .font(AuraType.footnote)
                        Button {
                            conditions.removeAll { $0 == c }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.caption)
                        }
                        .buttonStyle(.plain)
                    }
                    .foregroundStyle(AuraPalette.onPrimaryContainer)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(AuraPalette.primaryContainer))
                }
            }
            Spacer()
        }
        .padding(.horizontal, AuraSpacing.lg)
    }

    private var readyStep: some View {
        ZStack {
            HeroGradientBackground(variant: .guidance(.allClear))
            VStack(spacing: AuraSpacing.md) {
                ZStack {
                    Circle().fill(.white.opacity(0.2))
                    Image(systemName: "checkmark")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundStyle(.white)
                }
                .frame(width: 96, height: 96)
                Text("You're set").font(AuraType.title1).foregroundStyle(.white)
                Text("Log your first symptom from the Home screen whenever you notice something off.")
                    .font(AuraType.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AuraSpacing.xl)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: AuraRadius.xl, style: .continuous))
        .padding()
    }

    // MARK: - Bottom bar

    private var bottomBar: some View {
        HStack {
            if step > 0 && step < stepCount - 1 {
                Button("Skip for now") { onFinish() }
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
            Spacer()
            Button {
                if step == stepCount - 1 { onFinish() }
                else { withAnimation { step += 1 } }
            } label: {
                Text(step == stepCount - 1 ? "Start tracking" : "Next")
                    .font(AuraType.headline)
                    .padding(.horizontal, AuraSpacing.xl)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(AuraPalette.primary)
        }
    }
}

import SwiftUI

/// Row of pill segments at the top of Onboarding. Filled to the current step.
struct StepIndicator: View {
    let total: Int
    let current: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { i in
                Capsule()
                    .fill(i <= current ? AuraPalette.primary : AuraPalette.surfaceVariant.opacity(0.6))
                    .frame(height: 4)
            }
        }
    }
}

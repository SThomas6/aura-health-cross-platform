import SwiftUI

/// Dismissible chip used in the History active-filter row. Tap or trailing
/// `xmark` removes the filter. Capsule shape, primary-container background.
struct ActiveFilterChip: View {
    let label: String
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            Text(label)
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onPrimaryContainer)
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.caption2.bold())
                    .foregroundStyle(AuraPalette.onPrimaryContainer)
                    .frame(width: 18, height: 18)
                    .background(Circle().fill(AuraPalette.primaryContainer.opacity(0.6)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove filter \(label)")
        }
        .padding(.leading, 10)
        .padding(.vertical, 4)
        .padding(.trailing, 4)
        .background(Capsule().fill(AuraPalette.primaryContainer))
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 8) {
        ActiveFilterChip(label: "Severity 4–10", onDismiss: {})
        ActiveFilterChip(label: "From 1 Apr", onDismiss: {})
        ActiveFilterChip(label: "Tag · Stress", onDismiss: {})
    }
    .padding()
}

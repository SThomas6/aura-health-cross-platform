import SwiftUI

/// 7-day flow row for picking weekly medication days. ISO weekdays
/// (1 = Monday … 7 = Sunday).
struct WeekdayChips: View {
    @Binding var selected: Set<Int>

    private let days: [(Int, String)] = [
        (1, "M"), (2, "T"), (3, "W"), (4, "T"),
        (5, "F"), (6, "S"), (7, "S")
    ]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(days, id: \.0) { day in
                Button {
                    if selected.contains(day.0) { selected.remove(day.0) }
                    else { selected.insert(day.0) }
                } label: {
                    Text(day.1)
                        .font(AuraType.headline)
                        .frame(width: 36, height: 36)
                        .foregroundStyle(selected.contains(day.0)
                                         ? AuraPalette.onPrimary
                                         : AuraPalette.onSurfaceVariant)
                        .background(
                            Circle()
                                .fill(selected.contains(day.0)
                                      ? AuraPalette.primary
                                      : AuraPalette.surfaceVariant.opacity(0.6))
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    @Previewable @State var s: Set<Int> = [1, 3, 5]
    return WeekdayChips(selected: $s).padding()
}

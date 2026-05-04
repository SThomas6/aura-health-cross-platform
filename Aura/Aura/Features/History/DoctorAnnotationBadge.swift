import SwiftUI

/// Small banner shown above the SeverityHeroCard when a symptom log is
/// either marked "Reviewed & cleared" by a doctor visit or linked to a
/// specific diagnosis. Tap pushes the linked DoctorVisitDetail (cross-tab).
struct DoctorAnnotationBadge: View {
    enum State {
        case cleared(visitDoctorName: String)
        case linkedToDiagnosis(label: String, doctorName: String)
    }

    let state: State
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AuraSpacing.sm) {
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(tint.opacity(0.18)))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AuraType.headline)
                        .foregroundStyle(AuraPalette.onSurface)
                    Text(subtitle)
                        .font(AuraType.footnote)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.bold())
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
            .padding(AuraSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                    .fill(tint.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                    .strokeBorder(tint.opacity(0.3), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
    }

    private var symbol: String {
        switch state {
        case .cleared:            return "checkmark.seal.fill"
        case .linkedToDiagnosis:  return "stethoscope"
        }
    }
    private var tint: Color {
        switch state {
        case .cleared:            return AuraPalette.primary
        case .linkedToDiagnosis:  return AuraPalette.tertiary
        }
    }
    private var title: String {
        switch state {
        case .cleared:                              return "Reviewed & cleared"
        case .linkedToDiagnosis(let label, _):      return "Linked to \(label)"
        }
    }
    private var subtitle: String {
        switch state {
        case .cleared(let doc):                     return "by \(doc) — excluded from future AI analyses."
        case .linkedToDiagnosis(_, let doc):        return "Diagnosis from your visit with \(doc)."
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        DoctorAnnotationBadge(state: .cleared(visitDoctorName: "Dr. Aisha Patel"), action: {})
        DoctorAnnotationBadge(state: .linkedToDiagnosis(label: "Chronic migraine", doctorName: "Dr. Aisha Patel"), action: {})
    }
    .padding()
    .background(AuraPalette.background)
}

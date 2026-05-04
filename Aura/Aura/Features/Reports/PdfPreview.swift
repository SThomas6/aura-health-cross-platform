import SwiftUI

/// Placeholder PDF preview surface. Phase 4 wires real PDFKit rendering;
/// for now this renders a clean fake page so the layout reads correctly.
struct PdfPreview: View {
    let pageCount: Int

    var body: some View {
        VStack(spacing: AuraSpacing.sm) {
            HStack {
                Text("Preview")
                    .font(AuraType.title3)
                Spacer()
                MonoText("\(pageCount) PAGE\(pageCount == 1 ? "" : "S")",
                         font: AuraType.monoEyebrow,
                         color: AuraPalette.onSurfaceVariant)
            }

            ZStack {
                RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundStyle(AuraPalette.primary)
                        Text("AURA HEALTH")
                            .font(AuraType.monoEyebrow)
                            .tracking(0.8)
                            .foregroundStyle(AuraPalette.primary)
                        Spacer()
                        MonoText("Page 1", font: AuraType.monoMicro, color: .gray)
                    }
                    Rectangle().fill(Color.gray.opacity(0.15)).frame(height: 1)
                    Text("Symptom journal — last 30 days")
                        .font(.title3.bold()).foregroundStyle(.black)
                    ForEach(0..<6, id: \.self) { i in
                        Rectangle()
                            .fill(Color.gray.opacity(i.isMultiple(of: 2) ? 0.10 : 0.06))
                            .frame(height: 12)
                            .clipShape(Capsule())
                    }
                }
                .padding(AuraSpacing.md)
            }
            .frame(height: 200)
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
}

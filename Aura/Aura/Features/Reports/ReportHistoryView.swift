import SwiftUI

struct ReportHistoryView: View {
    @State private var reports = MockData.reports
    @State private var pendingDelete: HealthReport? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.sm) {
                if reports.isEmpty {
                    EmptyChartState(
                        title: "No past reports",
                        message: "Generated reports appear here.",
                        symbol: "doc.text"
                    )
                    .padding(.top, AuraSpacing.xxl)
                } else {
                    ForEach(reports) { r in
                        ReportRow(
                            report: r,
                            onOpen: {},      // QLPreview wired in Phase 4
                            onShare: {},
                            onDelete: { pendingDelete = r }
                        )
                    }
                }
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Past reports")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Delete this report?",
            isPresented: Binding(
                get: { pendingDelete != nil },
                set: { if !$0 { pendingDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let r = pendingDelete { reports.removeAll { $0.id == r.id } }
                pendingDelete = nil
            }
            Button("Cancel", role: .cancel) { pendingDelete = nil }
        }
    }
}

private struct ReportRow: View {
    let report: HealthReport
    let onOpen: () -> Void
    let onShare: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: AuraSpacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: AuraRadius.sm, style: .continuous)
                    .fill(AuraPalette.tertiary.opacity(0.18))
                Image(systemName: "doc.text.fill")
                    .foregroundStyle(AuraPalette.tertiary)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 2) {
                MonoText(generated, font: AuraType.monoFootnote, color: AuraPalette.onSurfaceVariant)
                Text("\(report.totalLogCount) logs · avg severity \(report.averageSeverity.map { String(format: "%.1f", $0) } ?? "—")")
                    .font(AuraType.subheadline)
            }
            Spacer()
            HStack(spacing: 0) {
                Button(action: onOpen) {
                    Image(systemName: "eye")
                        .padding(10)
                }
                .buttonStyle(.plain)
                Button(action: onShare) {
                    Image(systemName: "square.and.arrow.up")
                        .padding(10)
                }
                .buttonStyle(.plain)
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundStyle(AuraPalette.error)
                        .padding(10)
                }
                .buttonStyle(.plain)
            }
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

    private var generated: String {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy · HH:mm"
        return f.string(from: report.generatedAt)
    }
}

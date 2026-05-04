import SwiftUI

/// "Your details" card on AnalysisRunner. Full name + DOB picker + age range
/// preview. The "ON DEVICE ONLY" mono pill carries the privacy story.
struct ProfileCard: View {
    @Binding var displayName: String
    @Binding var dateOfBirth: Date?

    @State private var showDatePicker = false

    private var ageRange: String? {
        guard let dob = dateOfBirth else { return nil }
        let years = Calendar.current.dateComponents([.year], from: dob, to: Date()).year ?? 0
        switch years {
        case ..<18: return "Under 18"
        case 18..<25: return "18-24"
        case 25..<35: return "25-34"
        case 35..<45: return "35-44"
        case 45..<55: return "45-54"
        case 55..<65: return "55-64"
        case 65..<75: return "65-74"
        default: return "75+"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.md) {
            HStack {
                Text("Your details")
                    .font(AuraType.title3)
                Spacer()
                onDevicePill
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Full name")
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                TextField("e.g. Steffan Thomas", text: $displayName)
                    .textInputAutocapitalization(.words)
                    .padding(AuraSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                            .fill(AuraPalette.surfaceVariant.opacity(0.45))
                    )
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Date of birth")
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                HStack {
                    Text(dateOfBirth.map { format($0) } ?? "Not set")
                        .font(AuraType.body)
                        .foregroundStyle(dateOfBirth == nil
                                         ? AuraPalette.onSurfaceVariant
                                         : AuraPalette.onSurface)
                    Spacer()
                    Button(dateOfBirth == nil ? "Set" : "Change") {
                        showDatePicker = true
                    }
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.primary)
                }
                .padding(AuraSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                        .fill(AuraPalette.surfaceVariant.opacity(0.45))
                )
                Text(ageRangeText)
                    .font(AuraType.caption)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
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
        .sheet(isPresented: $showDatePicker) {
            NavigationStack {
                DatePicker("Date of birth",
                           selection: Binding(
                            get: { dateOfBirth ?? Date() },
                            set: { dateOfBirth = $0 }),
                           in: ...Date(),
                           displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding()
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") { showDatePicker = false }.bold()
                        }
                    }
            }
            .presentationDetents([.medium])
        }
    }

    private var onDevicePill: some View {
        Text("ON DEVICE ONLY")
            .font(AuraType.monoEyebrow)
            .tracking(0.8)
            .foregroundStyle(AuraPalette.onPrimaryContainer)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill(AuraPalette.primaryContainer))
    }

    private var ageRangeText: String {
        if let r = ageRange {
            return "We never send the date itself — just an age range like \"\(r)\"."
        }
        return "We never send the date itself — just an age range like \"25-34\"."
    }

    private func format(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d MMMM yyyy"
        return f.string(from: d)
    }
}

import SwiftUI

struct DemographicProfileView: View {
    @State private var dateOfBirth: Date? = MockData.userProfile.dateOfBirth
    @State private var sex: BiologicalSex = MockData.userProfile.biologicalSex ?? .preferNotToSay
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
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                section(title: "Date of birth") {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(dateOfBirth.map { format($0) } ?? "Not set")
                                .font(AuraType.body)
                                .foregroundStyle(dateOfBirth == nil
                                                 ? AuraPalette.onSurfaceVariant
                                                 : AuraPalette.onSurface)
                            Spacer()
                            Button(dateOfBirth == nil ? "Set" : "Change") { showDatePicker = true }
                                .font(AuraType.footnote)
                                .foregroundStyle(AuraPalette.primary)
                        }
                        .padding(AuraSpacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                                .fill(AuraPalette.surfaceVariant.opacity(0.45))
                        )
                        if let r = ageRange {
                            Text("Used to derive an age bracket (\(r)). Sent as text — your real DOB never leaves the device.")
                                .font(AuraType.caption)
                                .foregroundStyle(AuraPalette.onSurfaceVariant)
                        }
                    }
                }

                section(title: "Biological sex") {
                    SexRadioGroup(value: $sex)
                    Text("'Prefer not to say' drops the field from the AI prompt entirely.")
                        .font(AuraType.caption)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                }
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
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

    @ViewBuilder
    private func section<Content: View>(title: String, @ViewBuilder _ body: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text(title).font(AuraType.title3)
            body()
        }
    }

    private func format(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d MMMM yyyy"
        return f.string(from: d)
    }
}

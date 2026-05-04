import SwiftUI

struct HistoryView: View {
    @Environment(\.navigation) private var navigation
    @Environment(\.symptomStore) private var symptomStore

    @State private var conditions = MockData.healthConditions
    @State private var filter = HistoryFilterModel()
    @State private var showLogSheet = false
    @State private var showFilterSheet = false

    private var filtered: [SymptomLog] {
        filter.apply(to: symptomStore.logs)
    }

    private var ongoing: [SymptomLog] {
        filtered.filter(\.isOngoing)
    }

    /// Group filtered, non-ongoing logs by health condition. (No real link
    /// table yet — every condition gets the same logs as a placeholder until
    /// Phase 2 wires the real M:N relationship.)
    private var conditionGroups: [(condition: HealthCondition, logs: [SymptomLog])] {
        // Placeholder: empty until persistence is wired.
        []
    }

    private var otherEnded: [SymptomLog] {
        filtered.filter { !$0.isOngoing }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                if !filter.activeChips.isEmpty {
                    activeFilterRow
                }
                if filtered.isEmpty {
                    emptyState
                } else {
                    if !ongoing.isEmpty {
                        section(title: "Ongoing", count: ongoing.count, logs: ongoing)
                    }
                    ForEach(conditionGroups, id: \.condition.id) { group in
                        section(title: group.condition.name, count: group.logs.count, logs: group.logs)
                    }
                    if !otherEnded.isEmpty {
                        section(
                            title: ongoing.isEmpty && conditionGroups.isEmpty ? "Recent" : "Other ended",
                            count: otherEnded.count,
                            logs: otherEnded
                        )
                    }
                }
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .searchable(text: $filter.query, prompt: "Search logs")
        .navigationTitle("Symptoms")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showFilterSheet = true } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                        if filter.isActive {
                            Circle()
                                .fill(AuraPalette.error)
                                .frame(width: 8, height: 8)
                                .offset(x: 4, y: -2)
                        }
                    }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button { showLogSheet = true } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showFilterSheet) {
            HistoryFilterSheet(filter: filter, availableTags: Catalog.contextTags)
                .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showLogSheet) {
            NavigationStack { LogSymptomView() }
        }
    }

    // MARK: - Sections

    private func section(title: String, count: Int, logs: [SymptomLog]) -> some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack {
                Text(title)
                    .font(AuraType.title3)
                    .foregroundStyle(AuraPalette.onBackground)
                SectionCountChip(count: count)
                Spacer()
            }
            VStack(spacing: AuraSpacing.xs) {
                ForEach(logs) { log in
                    Button {
                        navigation.symptomsPath.append(SymptomDestination.detail(log))
                    } label: {
                        LogCard(log: log)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Active filter row

    private var activeFilterRow: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.xs) {
            HStack {
                Text("\(filter.activeChips.count) filter\(filter.activeChips.count == 1 ? "" : "s") active")
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                Spacer()
                Button("Clear all") { filter.clear() }
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.primary)
            }
            FlowLayout(spacing: 6) {
                ForEach(filter.activeChips, id: \.id) { chip in
                    ActiveFilterChip(label: chip.label, onDismiss: chip.remove)
                }
            }
        }
    }

    // MARK: - Empty state

    private var emptyState: some View {
        EmptyChartState(
            title: filter.isActive ? "No matching symptoms" : "No symptoms logged yet",
            message: filter.isActive
                ? "Try clearing some filters."
                : "Tap + above to log your first episode.",
            symbol: "magnifyingglass",
            ctaTitle: filter.isActive ? "Clear filters" : nil,
            ctaAction: filter.isActive ? { filter.clear() } : nil
        )
        .padding(.vertical, AuraSpacing.lg)
    }
}

#Preview {
    NavigationStack { HistoryView() }
        .environment(\.navigation, NavigationCoordinator())
}

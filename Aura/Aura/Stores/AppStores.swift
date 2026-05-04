import SwiftUI
import AuraShared

/// All five stores are SQLite-backed via the KMP shared module.
/// Construction is genuinely free — `repo` is `lazy var` so the KMP
/// container (and the SQLite migrations + seed loop) only initialize
/// the first time a store actually needs the repo, which happens in
/// `load()` from `RootView`'s `.task` — well after the first frame is
/// on screen. This is what stops the black-screen-on-Xcode-launch issue
/// where the debugger attach was making KMP init slow enough to miss
/// the launch-screen handoff window.

// MARK: - SymptomStore

@Observable
final class SymptomStore {
    @ObservationIgnored
    private lazy var repo = Shared.container.symptomLogRepository
    private(set) var logs: [SymptomLog] = []
    private(set) var loaded = false

    func load() async {
        seedIfNeeded()
        await reload()
        loaded = true
    }

    func upsert(_ log: SymptomLog) {
        // If editing an existing log, find any photos that were attached
        // before but aren't anymore — delete their encrypted files so we
        // don't leak storage.
        if let prev = logs.first(where: { $0.id == log.id }) {
            let removed = Set(prev.photoIds).subtracting(log.photoIds)
            PhotoService.shared.deleteAll(ids: Array(removed))
        }
        repo.upsert(log: log.asShared)
        Task { await reload() }
    }

    func delete(_ id: UUID) {
        // Delete encrypted photo files before the cascade clears the rows.
        if let log = logs.first(where: { $0.id == id }) {
            PhotoService.shared.deleteAll(ids: log.photoIds)
        }
        repo.delete(id: id.uuidString)
        Task { await reload() }
    }

    @MainActor
    private func reload() async {
        let kotlinLogs = repo.allOnce()
        logs = kotlinLogs
            .map { SymptomLog(shared: $0) }
            .sorted { $0.startAt > $1.startAt }
    }

    @MainActor
    private func seedIfNeeded() {
        let key = "aura.seed.symptoms.v1"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        for log in MockData.symptomLogs {
            repo.upsert(log: log.asShared)
        }
        UserDefaults.standard.set(true, forKey: key)
    }
}

// MARK: - DoctorVisitStore

@Observable
final class DoctorVisitStore {
    @ObservationIgnored
    private lazy var repo = Shared.container.doctorVisitRepository
    private(set) var visits: [DoctorVisit] = []
    private(set) var loaded = false

    func load() async {
        seedIfNeeded()
        await reload()
        loaded = true
    }

    func upsert(_ visit: DoctorVisit, diagnoses: [DoctorDiagnosis] = []) {
        repo.upsert(visit: visit.asShared, diagnoses: diagnoses.map { $0.asShared })
        Task { await reload() }
    }

    func delete(_ id: UUID) {
        repo.delete(id: id.uuidString)
        Task { await reload() }
    }

    /// Reads the diagnoses for a visit on demand. Used by DoctorVisitDetailView.
    func diagnoses(for visitId: UUID) -> [DoctorDiagnosis] {
        repo.diagnoses(visitId: visitId.uuidString)
            .map { DoctorDiagnosis(shared: $0) }
    }

    @MainActor
    private func reload() async {
        visits = repo.allVisitsOnce()
            .map { DoctorVisit(shared: $0) }
            .sorted { $0.visitDate > $1.visitDate }
    }

    @MainActor
    private func seedIfNeeded() {
        let key = "aura.seed.doctorVisits.v1"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        for visit in MockData.doctorVisits {
            repo.upsert(visit: visit.asShared, diagnoses: [])
        }
        UserDefaults.standard.set(true, forKey: key)
    }
}

// MARK: - MedicationStore

@Observable
final class MedicationStore {
    @ObservationIgnored
    private lazy var repo = Shared.container.medicationRepository
    private(set) var reminders: [MedicationReminder] = []
    private(set) var loaded = false

    func load() async {
        seedIfNeeded()
        await reload()
        loaded = true
    }

    func upsert(_ med: MedicationReminder) {
        repo.upsert(reminder: med.asShared)
        // Sequence reload + reschedule in a single Task so a rapid double
        // upsert can't interleave the notification cancel/add cycle.
        Task {
            await reload()
            await NotificationService.shared.reschedule(med)
        }
    }

    func delete(_ id: UUID) {
        repo.delete(id: id.uuidString)
        Task {
            await reload()
            await NotificationService.shared.cancel(reminderId: id)
        }
    }

    func setEnabled(_ id: UUID, _ enabled: Bool) {
        guard let m = reminders.first(where: { $0.id == id }) else { return }
        let updated = MedicationReminder(
            id: m.id, name: m.name, dosage: m.dosage,
            frequency: m.frequency, timeOfDayMinutes: m.timeOfDayMinutes,
            enabled: enabled, createdAt: m.createdAt
        )
        upsert(updated)
    }

    @MainActor
    private func reload() async {
        reminders = repo.allRemindersOnce().map { MedicationReminder(shared: $0) }
    }

    @MainActor
    private func seedIfNeeded() {
        let key = "aura.seed.medications.v1"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        for med in MockData.medications {
            repo.upsert(reminder: med.asShared)
        }
        UserDefaults.standard.set(true, forKey: key)
    }
}

// MARK: - AnalysisStore

@Observable
final class AnalysisStore {
    @ObservationIgnored
    private lazy var repo = Shared.container.analysisRepository
    private(set) var runs: [AnalysisRun] = []
    private(set) var loaded = false

    func load() async {
        seedIfNeeded()
        await reload()
        loaded = true
    }

    func add(_ run: AnalysisRun) {
        repo.upsert(run: run.asShared)
        Task { await reload() }
    }

    func delete(_ id: UUID) {
        repo.delete(id: id.uuidString)
        Task { await reload() }
    }

    @MainActor
    private func reload() async {
        runs = repo.allOnce()
            .map { AnalysisRun(shared: $0) }
            .sorted { $0.completedAt > $1.completedAt }
    }

    @MainActor
    private func seedIfNeeded() {
        let key = "aura.seed.analysis.v1"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        for run in MockData.analysisRuns {
            repo.upsert(run: run.asShared)
        }
        UserDefaults.standard.set(true, forKey: key)
    }
}

// MARK: - HealthConditionStore

@Observable
final class HealthConditionStore {
    @ObservationIgnored
    private lazy var repo = Shared.container.healthConditionRepository
    private(set) var conditions: [HealthCondition] = []
    private(set) var loaded = false

    func load() async {
        seedIfNeeded()
        await reload()
        loaded = true
    }

    func upsert(_ c: HealthCondition) {
        repo.upsert(c: c.asShared)
        Task { await reload() }
    }

    func delete(_ id: UUID) {
        repo.delete(id: id.uuidString)
        Task { await reload() }
    }

    @MainActor
    private func reload() async {
        conditions = repo.allOnce().map { HealthCondition(shared: $0) }
    }

    @MainActor
    private func seedIfNeeded() {
        let key = "aura.seed.conditions.v1"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        for c in MockData.healthConditions {
            repo.upsert(c: c.asShared)
        }
        UserDefaults.standard.set(true, forKey: key)
    }
}

// MARK: - Environment plumbing

extension EnvironmentValues {
    @Entry var symptomStore: SymptomStore = SymptomStore()
    @Entry var doctorVisitStore: DoctorVisitStore = DoctorVisitStore()
    @Entry var medicationStore: MedicationStore = MedicationStore()
    @Entry var analysisStore: AnalysisStore = AnalysisStore()
    @Entry var healthConditionStore: HealthConditionStore = HealthConditionStore()
    @Entry var healthMetricStore: HealthMetricStore = HealthMetricStore()
}

import SwiftUI

/// iOS tab shell. Each tab has its own `NavigationStack` bound to a path
/// owned by `NavigationCoordinator`, so cross-tab pushes work (e.g. a
/// DoctorAnnotationBadge tap on a symptom detail can push Doctor visit
/// detail onto the Doctor tab's stack and switch tabs in one move).
struct RootView: View {
    @State private var coordinator = NavigationCoordinator()
    @State private var symptomStore = SymptomStore()
    @State private var doctorVisitStore = DoctorVisitStore()
    @State private var medicationStore = MedicationStore()
    @State private var analysisStore = AnalysisStore()
    @State private var healthConditionStore = HealthConditionStore()
    @State private var healthMetricStore = HealthMetricStore()
    @State private var lockController = AppLockController()

    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if lockController.isLocked {
                BiometricLockView(
                    onUnlock: { lockController.unlock() },
                    onDisableLock: {
                        // User can't authenticate (biometrics removed/unavailable);
                        // disable lock so they aren't trapped out of their data.
                        lockController.lockEnabled = false
                        lockController.unlock()
                    }
                )
            } else {
                tabShell
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // Only lock on `.background` — never on `.inactive`. The system
            // briefly flips to `.inactive` whenever it presents Face ID UI,
            // a system alert, Control Center, or the app switcher preview.
            // Locking on `.inactive` would re-lock the app the instant the
            // user passes Face ID (since Face ID itself triggers `.inactive`).
            if phase == .background {
                lockController.lock()
            }
        }
        .task {
            // Load all five stores in parallel — keeps the first frame
            // unblocked so the view renders immediately on launch.
            async let s: () = symptomStore.load()
            async let d: () = doctorVisitStore.load()
            async let m: () = medicationStore.load()
            async let a: () = analysisStore.load()
            async let c: () = healthConditionStore.load()
            async let h: () = healthMetricStore.load()
            _ = await (s, d, m, a, c, h)

            // Notification wiring — done after stores load so we can pass
            // the medication list through to rescheduleAll.
            UNUserNotificationCenter.current().delegate = NotificationActionHandler.shared
            NotificationActionHandler.shared.medicationStore = medicationStore
            NotificationService.shared.registerCategories()
            await NotificationService.shared.rescheduleAll(
                medicationStore.reminders,
                globallyEnabled: UserDefaults.standard.object(forKey: "aura.medicationsGloballyEnabled") as? Bool ?? true
            )
        }
    }

    private var tabShell: some View {
        TabView(selection: $coordinator.selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(NavigationCoordinator.Tab.home)

            NavigationStack(path: $coordinator.symptomsPath) {
                HistoryView()
                    .navigationDestination(for: SymptomDestination.self) { dest in
                        switch dest {
                        case .detail(let log): SymptomDetailView(log: log)
                        case .edit(let log):   LogSymptomView(editing: log)
                        }
                    }
            }
            .tabItem {
                Label("Symptoms", systemImage: "list.bullet.clipboard.fill")
            }
            .tag(NavigationCoordinator.Tab.symptoms)

            NavigationStack(path: $coordinator.doctorPath) {
                DoctorListView()
                    .navigationDestination(for: DoctorDestination.self) { dest in
                        switch dest {
                        case .detail(let visit):  DoctorVisitDetailView(visit: visit)
                        case .editor(let visit):  DoctorVisitEditorView(editing: visit)
                        }
                    }
            }
            .tabItem {
                Label("Doctor", systemImage: "stethoscope")
            }
            .tag(NavigationCoordinator.Tab.doctor)

            NavigationStack(path: $coordinator.analysisPath) {
                AnalysisHistoryView()
                    .navigationDestination(for: AnalysisDestination.self) { dest in
                        switch dest {
                        case .detail(let run): AnalysisDetailView(run: run)
                        case .runner:          AnalysisRunnerView()
                        }
                    }
            }
            .tabItem {
                Label("Analysis", systemImage: "sparkles")
            }
            .tag(NavigationCoordinator.Tab.analysis)
        }
        .tint(AuraPalette.primary)
        .environment(\.navigation, coordinator)
        .environment(\.symptomStore, symptomStore)
        .environment(\.doctorVisitStore, doctorVisitStore)
        .environment(\.medicationStore, medicationStore)
        .environment(\.analysisStore, analysisStore)
        .environment(\.healthConditionStore, healthConditionStore)
        .environment(\.healthMetricStore, healthMetricStore)
        .environment(\.appLockController, lockController)
    }
}

extension EnvironmentValues {
    @Entry var appLockController: AppLockController = AppLockController()
}

#Preview {
    RootView()
}

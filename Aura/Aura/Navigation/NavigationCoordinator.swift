import SwiftUI

/// Cross-tab + per-tab navigation state. Plumbed via `@Environment` so any
/// view can switch tabs (e.g. Home "View history" → Symptoms tab) or push
/// onto another tab's stack (e.g. LogDetail DoctorAnnotationBadge → Doctor
/// tab's visit detail).
@Observable
final class NavigationCoordinator {
    enum Tab: Hashable {
        case home
        case symptoms
        case doctor
        case analysis
    }

    var selectedTab: Tab = .home

    // Per-tab paths. Each NavigationStack in RootView binds to one of these.
    var symptomsPath = NavigationPath()
    var doctorPath = NavigationPath()
    var analysisPath = NavigationPath()

    // MARK: - Cross-tab actions

    func switchToSymptoms() {
        selectedTab = .symptoms
    }

    func openSymptom(_ log: SymptomLog) {
        selectedTab = .symptoms
        symptomsPath.append(SymptomDestination.detail(log))
    }

    func openDoctorVisit(_ visit: DoctorVisit) {
        selectedTab = .doctor
        doctorPath.append(DoctorDestination.detail(visit))
    }

    func openAnalysisRun(_ run: AnalysisRun) {
        selectedTab = .analysis
        analysisPath.append(AnalysisDestination.detail(run))
    }
}

enum SymptomDestination: Hashable {
    case detail(SymptomLog)
    case edit(SymptomLog)
}

enum DoctorDestination: Hashable {
    case detail(DoctorVisit)
    case editor(DoctorVisit?)
}

enum AnalysisDestination: Hashable {
    case detail(AnalysisRun)
    case runner
}

/// Convenience environment key.
extension EnvironmentValues {
    @Entry var navigation: NavigationCoordinator = NavigationCoordinator()
}

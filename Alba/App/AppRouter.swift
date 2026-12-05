import SwiftUI

enum AppRoute: Hashable {
    case profile
    case labs
    case nutritionActivity
    case workouts
    case mindfulness
    case skincare
    case sleep
    case medicalCalendar
    case learning
    case styleOutfit
    case weeklyReport
    case immersiveTree
    case settings
}

@Observable
@MainActor
final class AppRouter {
    var selectedTab: MainTab = .home
    var homePath: [AppRoute] = []
    var healthPath: [AppRoute] = []
    var bodyPath: [AppRoute] = []
    var mindPath: [AppRoute] = []

    func open(_ route: AppRoute) {
        HapticService.shared.selection()
        switch selectedTab {
        case .home:
            homePath.append(route)
        case .health:
            healthPath.append(route)
        case .body:
            bodyPath.append(route)
        case .mind:
            mindPath.append(route)
        case .report:
            selectedTab = .home
            homePath.append(route)
        }
    }

    func switchTab(to tab: MainTab) {
        withAnimation(AlbaMotion.tabSwitch) {
            selectedTab = tab
        }
    }
}

@ViewBuilder
func destinationView(for route: AppRoute) -> some View {
    switch route {
    case .profile:
        ProfileView()
    case .labs:
        HealthLabsView()
    case .nutritionActivity:
        NutritionActivityView()
    case .workouts:
        WorkoutsView()
    case .mindfulness:
        MindfulnessView()
    case .skincare:
        SkincareView()
    case .sleep:
        SleepView()
    case .medicalCalendar:
        MedicalCalendarView()
    case .learning:
        LearningView()
    case .styleOutfit:
        StyleOutfitView()
    case .weeklyReport:
        WeeklyReportView()
    case .immersiveTree:
        ImmersiveTreeView()
    case .settings:
        SettingsView()
    }
}

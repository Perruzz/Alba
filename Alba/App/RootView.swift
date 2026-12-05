import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager
    @Environment(AppRouter.self) private var router

    @Query private var profiles: [UserProfile]
    @Binding var isAppLocked: Bool
    @Binding var isInPrivacyCover: Bool

    @State private var didCheckInitialLock = false

    private var activeProfile: UserProfile? {
        profiles.first
    }

    private var preferredScheme: ColorScheme? {
        guard let mode = activeProfile?.appearanceMode else { return .light }
        switch mode {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }

    var body: some View {
        ZStack {
            Group {
                if let profile = activeProfile, profile.hasCompletedOnboarding {
                    MainTabShell(profile: profile)
                } else {
                    OnboardingView()
                }
            }

            if isAppLocked || isInPrivacyCover {
                PrivacyShieldView(isLocked: isAppLocked) {
                    Task {
                        let ok = await BiometricAuthService.authenticate()
                        if ok {
                            withAnimation(AlbaMotion.gentle) {
                                isAppLocked = false
                                isInPrivacyCover = false
                            }
                        }
                    }
                }
                .transition(.opacity)
                .zIndex(99)
            }
        }
        .preferredColorScheme(preferredScheme)
        .onAppear {
            ensureProfileExists()
            if !didCheckInitialLock {
                didCheckInitialLock = true
                if activeProfile?.biometricLockEnabled == true {
                    isAppLocked = true
                    isInPrivacyCover = true
                    Task {
                        let ok = await BiometricAuthService.authenticate()
                        if ok {
                            withAnimation(AlbaMotion.gentle) {
                                isAppLocked = false
                                isInPrivacyCover = false
                            }
                        }
                    }
                }
            }
        }
    }

    private func ensureProfileExists() {
        if profiles.isEmpty {
            let newProfile = UserProfile()
            modelContext.insert(newProfile)
            try? modelContext.save()
        }
    }
}

struct MainTabShell: View {
    @Environment(WellnessProgressManager.self) private var progressManager
    @Environment(AppRouter.self) private var router

    let profile: UserProfile

    var body: some View {
        @Bindable var bindableRouter = router

        ZStack(alignment: .bottom) {
            Group {
                switch router.selectedTab {
                case .home:
                    NavigationStack(path: $bindableRouter.homePath) {
                        HomeView()
                            .navigationDestination(for: AppRoute.self) { destinationView(for: $0) }
                    }
                case .health:
                    NavigationStack(path: $bindableRouter.healthPath) {
                        HealthHubView()
                            .navigationDestination(for: AppRoute.self) { destinationView(for: $0) }
                    }
                case .body:
                    NavigationStack(path: $bindableRouter.bodyPath) {
                        BodyHubView()
                            .navigationDestination(for: AppRoute.self) { destinationView(for: $0) }
                    }
                case .mind:
                    NavigationStack(path: $bindableRouter.mindPath) {
                        MindHubView()
                            .navigationDestination(for: AppRoute.self) { destinationView(for: $0) }
                    }
                case .report:
                    NavigationStack {
                        WeeklyReportView()
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 10) {
                if let toast = progressManager.activeToast {
                    SapToastBanner(points: toast.points, reason: toast.reason)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                AlbaFloatingTabBar(selectedTab: $bindableRouter.selectedTab)
            }
            .padding(.bottom, 6)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

struct PrivacyShieldView: View {
    let isLocked: Bool
    let onUnlock: () -> Void

    var body: some View {
        ZStack {
            AlbaTheme.backgroundPrimary
                .ignoresSafeArea()
            VStack(spacing: 20) {
                WellnessTreeCanvas(stage: .chiomaRigogliosa, isInAutumnalRest: false, interactive: false)
                    .frame(width: 190, height: 190)
                Text("Alba è protetta")
                    .font(AlbaTypography.title)
                    .foregroundStyle(AlbaTheme.textPrimary)
                Text("I tuoi dati sanitari e personali sono custoditi localmente sul dispositivo.")
                    .font(AlbaTypography.caption)
                    .foregroundStyle(AlbaTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
                if isLocked {
                    AlbaPrimaryButton(
                        title: "Sblocca con \(BiometricAuthService.biometryDisplayName)",
                        icon: "faceid",
                        isFullWidth: false,
                        action: onUnlock
                    )
                }
            }
        }
    }
}

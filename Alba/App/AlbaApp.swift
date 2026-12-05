import Foundation
import SwiftData
import SwiftUI

enum AlbaModelContainer {
    static let schema = Schema([
        UserProfile.self,
        BodyMeasurement.self,
        LabReport.self,
        LabResult.self,
        VitalSignEntry.self,
        DailyActivityRecord.self,
        MealEntry.self,
        WorkoutLog.self,
        MeditationSessionLog.self,
        MoodJournalEntry.self,
        SkincareCompletionLog.self,
        SleepRecord.self,
        MedicalAppointment.self,
        CulturalArticle.self,
        RSSFeedSource.self,
        OutfitEntry.self,
        SapEvent.self,
        WeeklyReportRecord.self
    ])

    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        if inMemory {
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            return try ModelContainer(for: schema, configurations: [config])
        }

        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let dbDir = appSupport.appendingPathComponent("Alba/Database", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dbDir.path) {
            try FileManager.default.createDirectory(
                at: dbDir,
                withIntermediateDirectories: true,
                attributes: [.protectionKey: FileProtectionType.complete]
            )
        }
        let storeURL = dbDir.appendingPathComponent("Alba.sqlite")
        let config = ModelConfiguration(schema: schema, url: storeURL)
        let container = try ModelContainer(for: schema, configurations: [config])

        // Applica protezione completa anche ai file SQLite generati
        for ext in ["", "-wal", "-shm"] {
            let fileURL = URL(fileURLWithPath: storeURL.path + ext)
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try? FileManager.default.setAttributes(
                    [.protectionKey: FileProtectionType.complete],
                    ofItemAtPath: fileURL.path
                )
            }
        }
        return container
    }
}

@main
struct AlbaApp: App {
    @Environment(\.scenePhase) private var scenePhase

    private let modelContainer: ModelContainer
    @State private var progressManager = WellnessProgressManager()
    @State private var router = AppRouter()
    @State private var isAppLocked = false
    @State private var isInPrivacyCover = false

    init() {
        #if DEBUG
        let screenshotScreen = Self.screenshotDemoScreen()
        let useInMemory = screenshotScreen != nil
        #else
        let useInMemory = false
        #endif

        let initialRouter = AppRouter()

        do {
            let container = try AlbaModelContainer.makeContainer(inMemory: useInMemory)
            self.modelContainer = container
            let mainContext = container.mainContext
            DemoDataSeeder.seedCulturalArticlesIfNeeded(in: mainContext)

            #if DEBUG
            if let screen = screenshotScreen {
                let profile = UserProfile()
                mainContext.insert(profile)
                DemoDataSeeder.populateDemoData(in: mainContext, profile: profile)
                profile.hasCompletedOnboarding = true
                profile.biometricLockEnabled = false
                profile.appearanceMode = .light
                // Porta l'Albero del Benessere allo stadio avanzato "Fioritura" per gli screenshot demo
                // mantenendo realistico il contatore giornaliero di linfa.
                mainContext.insert(SapEvent(date: Date().addingDays(-15), action: .workoutCompleted, points: 230, note: "Percorso precedente"))
                try? mainContext.save()

                switch screen {
                case "home-tree":
                    initialRouter.selectedTab = .home
                case "labs":
                    initialRouter.selectedTab = .health
                    initialRouter.healthPath = [.labs]
                case "nutrition":
                    initialRouter.selectedTab = .body
                    initialRouter.bodyPath = [.nutritionActivity]
                case "skincare":
                    initialRouter.selectedTab = .mind
                    initialRouter.mindPath = [.skincare]
                case "mindfulness":
                    initialRouter.selectedTab = .mind
                    initialRouter.mindPath = [.mindfulness]
                case "sleep":
                    initialRouter.selectedTab = .health
                    initialRouter.healthPath = [.sleep]
                case "weekly-report":
                    initialRouter.selectedTab = .report
                default:
                    initialRouter.selectedTab = .home
                }
            }
            #endif
        } catch {
            fatalError("Impossibile inizializzare il database locale SwiftData di Alba: \(error)")
        }

        _router = State(initialValue: initialRouter)
    }

    #if DEBUG
    private static func screenshotDemoScreen() -> String? {
        let args = ProcessInfo.processInfo.arguments
        guard let idx = args.firstIndex(of: "-screenshot-demo"),
              idx + 1 < args.count else {
            return nil
        }
        return args[idx + 1]
    }
    #endif

    var body: some Scene {
        WindowGroup {
            RootView(isAppLocked: $isAppLocked, isInPrivacyCover: $isInPrivacyCover)
                .environment(progressManager)
                .environment(router)
                .modelContainer(modelContainer)
        }
        .onChange(of: scenePhase) { _, newPhase in
            let profiles = (try? modelContainer.mainContext.fetch(FetchDescriptor<UserProfile>())) ?? []
            let lockEnabled = profiles.first?.biometricLockEnabled ?? false

            switch newPhase {
            case .inactive, .background:
                if lockEnabled {
                    isInPrivacyCover = true
                    if newPhase == .background {
                        isAppLocked = true
                    }
                }
            case .active:
                if !lockEnabled {
                    isInPrivacyCover = false
                    isAppLocked = false
                } else if !isAppLocked {
                    isInPrivacyCover = false
                }
            @unknown default:
                break
            }
        }
    }
}

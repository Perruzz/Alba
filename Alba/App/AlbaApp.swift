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
        do {
            let container = try AlbaModelContainer.makeContainer()
            self.modelContainer = container
            let mainContext = container.mainContext
            DemoDataSeeder.seedCulturalArticlesIfNeeded(in: mainContext)
        } catch {
            fatalError("Impossibile inizializzare il database locale SwiftData di Alba: \(error)")
        }
    }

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

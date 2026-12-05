import PDFKit
import SwiftData
import SwiftUI

struct WeeklyReportView: View {
    @Environment(\.modelContext) private var modelContext

    @Query private var profiles: [UserProfile]
    @Query(sort: \BodyMeasurement.date, order: .reverse) private var measurements: [BodyMeasurement]
    @Query(sort: \LabResult.recordedAt, order: .reverse) private var labResults: [LabResult]
    @Query(sort: \VitalSignEntry.recordedAt, order: .reverse) private var vitals: [VitalSignEntry]
    @Query(sort: \DailyActivityRecord.date, order: .reverse) private var activities: [DailyActivityRecord]
    @Query(sort: \MealEntry.date, order: .reverse) private var meals: [MealEntry]
    @Query(sort: \WorkoutLog.date, order: .reverse) private var workouts: [WorkoutLog]
    @Query(sort: \SleepRecord.date, order: .reverse) private var sleepRecords: [SleepRecord]
    @Query(sort: \MeditationSessionLog.date, order: .reverse) private var meditations: [MeditationSessionLog]
    @Query(sort: \MoodJournalEntry.date, order: .reverse) private var moodEntries: [MoodJournalEntry]
    @Query(sort: \SkincareCompletionLog.date, order: .reverse) private var skincareLogs: [SkincareCompletionLog]
    @Query private var articles: [CulturalArticle]
    @Query(sort: \OutfitEntry.date, order: .reverse) private var outfits: [OutfitEntry]
    @Query(sort: \SapEvent.date, order: .reverse) private var sapEvents: [SapEvent]
    @Query(sort: \WeeklyReportRecord.generatedAt, order: .reverse) private var savedReports: [WeeklyReportRecord]

    @State private var previewingRecord: WeeklyReportRecord? = nil

    private var profile: UserProfile { profiles.first ?? UserProfile() }

    private var liveProtocol: WeeklyProtocolData {
        WeeklyProtocolEngine.buildProtocol(from: makeSnapshot())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                sundayBannerCard
                liveSummaryCard
                sectionsPreview
                savedArchiveSection
                MedicalDisclaimerBanner()
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Protocollo Settimanale")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $previewingRecord) { record in
            PDFReportPreviewSheet(record: record)
        }
    }

    private var sundayBannerCard: some View {
        AlbaCard(background: AlbaTheme.surfaceSecondary.opacity(0.75)) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("Edizione Domenica Mattina", systemImage: "sunrise.fill")
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.accentWarm)
                    Spacer()
                    AlbaStatusBadge(
                        text: profile.notificationsEnabled ? "Attiva dom. \(profile.weeklyReportHour):00" : "Manuale",
                        tone: profile.notificationsEnabled ? .optimal : .neutral
                    )
                }
                Text("Ogni domenica mattina Alba incrocia tutti i tuoi moduli per generare un bilancio sereno e un piano pratico per la settimana entrante.")
                    .font(AlbaTypography.caption)
                    .foregroundStyle(AlbaTheme.textSecondary)

                AlbaPrimaryButton(title: "Genera & Esporta PDF adesso", icon: "doc.richtext.fill") {
                    generateAndArchivePDF()
                }
            }
        }
    }

    private var liveSummaryCard: some View {
        let p = liveProtocol
        return AlbaCard {
            HStack(spacing: 16) {
                AlbaProgressRing(
                    progress: Double(p.overallBalanceScore) / 100.0,
                    lineWidth: 10,
                    size: 84,
                    tint: AlbaTheme.accentPrimaryDeep,
                    valueText: "\(p.overallBalanceScore)",
                    labelText: "su 100"
                )
                VStack(alignment: .leading, spacing: 5) {
                    Text("Anteprima Settimana Corrente")
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    Text(p.headline)
                        .font(AlbaTypography.cardTitle)
                        .foregroundStyle(AlbaTheme.textPrimary)
                    Text("Albero: \(p.treeStageTitle) · +\(p.weeklySapEarned) linfa")
                        .font(AlbaTypography.micro)
                        .foregroundStyle(AlbaTheme.textSecondary)
                }
            }
        }
    }

    private var sectionsPreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            AlbaSectionHeader(title: "Panoramica per Ambito", subtitle: "Stato, progressi e piano prossimo")
            ForEach(liveProtocol.sections) { sec in
                AlbaCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label(sec.areaTitle, systemImage: sec.iconName)
                                .font(AlbaTypography.cardTitle)
                                .foregroundStyle(AlbaTheme.textPrimary)
                            Spacer()
                            AlbaStatusBadge(
                                text: "\(sec.score)/100",
                                tone: sec.score >= 80 ? .optimal : (sec.score >= 62 ? .warning : .alert)
                            )
                        }
                        Text("**Come sei messo:** \(sec.currentState)")
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Text("**Progressi:** \(sec.progressNote)")
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textSecondary)
                        Text("**Da migliorare:** \(sec.focusToImprove)")
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.accentWarm)
                        Text("**Prossima settimana:** \(sec.nextWeekPlan)")
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Text("Esempi pratici: " + sec.exampleProducts.joined(separator: " · "))
                            .font(AlbaTypography.micro)
                            .foregroundStyle(AlbaTheme.textSecondary)
                    }
                }
            }
        }
    }

    private var savedArchiveSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            AlbaSectionHeader(title: "Storico PDF Archiviati", subtitle: "\(savedReports.count) protocolli")
            if savedReports.isEmpty {
                AlbaEmptyStateView(
                    icon: "doc.richtext",
                    title: "Nessun PDF archiviato",
                    message: "Tocca 'Genera & Esporta PDF adesso' per creare il tuo primo Protocollo Settimanale impaginato."
                )
            } else {
                ForEach(savedReports) { rec in
                    AlbaCard(padding: 13) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Protocollo \(rec.weekStart.italianShortDate) – \(rec.weekEnd.italianShortDate)")
                                    .font(AlbaTypography.cardTitle)
                                    .foregroundStyle(AlbaTheme.textPrimary)
                                Text("Score \(rec.balanceScore)/100 · Creato il \(rec.generatedAt.italianMediumDate)")
                                    .font(AlbaTypography.micro)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                            }
                            Spacer()
                            let pdfURL = SecureFileStore.fileURL(forRelativePath: rec.pdfRelativePath)
                            if FileManager.default.fileExists(atPath: pdfURL.path) {
                                ShareLink(item: pdfURL) {
                                    Image(systemName: "square.and.arrow.up")
                                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                                        .padding(8)
                                }
                            }
                            Button("Apri") {
                                previewingRecord = rec
                            }
                            .font(AlbaTypography.caption.weight(.semibold))
                            .foregroundStyle(AlbaTheme.accentWarm)
                        }
                    }
                }
            }
        }
    }

    private func generateAndArchivePDF() {
        let dataModel = liveProtocol
        let pdfData = WeeklyPDFRenderer.renderPDF(protocolData: dataModel)
        let fileName = "Alba_Protocollo_\(Int(Date().timeIntervalSince1970)).pdf"
        guard let relPath = try? SecureFileStore.saveData(pdfData, subfolder: .weeklyPDFs, fileName: fileName) else { return }

        let json = try? JSONEncoder().encode(dataModel)
        let record = WeeklyReportRecord(
            generatedAt: Date(),
            weekStart: dataModel.weekStart,
            weekEnd: dataModel.weekEnd,
            balanceScore: dataModel.overallBalanceScore,
            summaryHeadline: dataModel.headline,
            pdfRelativePath: relPath,
            jsonSnapshotData: json
        )
        modelContext.insert(record)
        try? modelContext.save()
        HapticService.shared.notification(.success)
        previewingRecord = record
    }

    private func makeSnapshot() -> WeeklyInputSnapshot {
        let weekAgo = Date().addingDays(-7)
        let sex = profile.sex

        var latestByKey: [String: LabResult] = [:]
        for item in labResults where latestByKey[item.markerKey] == nil {
            latestByKey[item.markerKey] = item
        }
        let outMarkers = latestByKey.values.compactMap { res -> (String, Double, String, LabValueStatus, String, [String])? in
            let status = LabReferenceCatalog.evaluate(markerKey: res.markerKey, value: res.value, sex: sex)
            guard status.isOutOfRange else { return nil }
            let def = LabReferenceCatalog.marker(forKey: res.markerKey)
            return (
                res.displayName,
                res.value,
                res.unit,
                status,
                LabReferenceCatalog.advice(for: res.markerKey, status: status),
                def?.exampleProducts ?? []
            )
        }

        let weekActivities = activities.filter { $0.date >= weekAgo }
        let avgSteps = weekActivities.isEmpty ? 0 : weekActivities.reduce(0) { $0 + $1.steps } / weekActivities.count

        let weekMeals = meals.filter { $0.date >= weekAgo }
        let mealDays = max(1, Set(weekMeals.map { $0.date.startOfDay }).count)
        let avgCal = weekMeals.reduce(0) { $0 + $1.calories } / Double(mealDays)
        let avgFiber = weekMeals.reduce(0) { $0 + $1.fiberGrams } / Double(mealDays)
        let avgVeggies = weekMeals.reduce(0) { $0 + $1.veggieServings } / Double(mealDays)

        let weekWorkouts = workouts.filter { $0.date >= weekAgo }
        let workoutMins = weekWorkouts.reduce(0) { $0 + $1.durationSeconds } / 60

        let weekSleep = sleepRecords.filter { $0.date >= weekAgo }
        let avgSleep = weekSleep.isEmpty ? 0 : weekSleep.reduce(0.0) { $0 + $1.totalHours } / Double(weekSleep.count)
        let avgRem = weekSleep.isEmpty ? 0 : weekSleep.reduce(0.0) { $0 + $1.remPercentage } / Double(weekSleep.count)

        let weekMeditations = meditations.filter { $0.date >= weekAgo }
        let medMinutes = weekMeditations.reduce(0) { $0 + $1.durationMinutes }

        let weekMoods = moodEntries.filter { $0.date >= weekAgo }
        let avgMood = weekMoods.isEmpty ? 3.5 : Double(weekMoods.reduce(0) { $0 + $1.moodLevel }) / Double(weekMoods.count)

        let weekSkincare = skincareLogs.filter { $0.date >= weekAgo }.count
        let weekOutfits = outfits.filter { $0.date >= weekAgo }.count
        let readArticles = articles.filter(\.isRead).count

        let treeSnapshot = WellnessTreeEngine.evaluate(events: sapEvents.map { ($0.date, $0.points) })

        return WeeklyInputSnapshot(
            userName: profile.name,
            sex: sex,
            ageYears: profile.ageYears,
            heightCm: profile.heightCm,
            activityLevel: profile.activityLevel,
            goal: profile.goal,
            dailyStepsGoal: profile.dailyStepsGoal,
            dailySleepGoalHours: profile.dailySleepGoalHours,
            skinType: profile.skinType,
            workEnvironment: profile.workEnvironment,
            skinConditions: profile.skinConditions,
            latestWeightKg: measurements.first?.weightKg ?? (sex == .uomo ? 76 : 62),
            previousWeightKg: measurements.dropFirst().first?.weightKg,
            latestWaistCm: measurements.first?.waistCm ?? (sex == .uomo ? 84 : 72),
            latestBodyFatPercent: measurements.first?.bodyFatPercent ?? (sex == .uomo ? 19 : 25),
            outOfRangeMarkers: outMarkers,
            totalLabMarkersCount: latestByKey.count,
            latestSystolic: vitals.first?.systolicMmHg,
            latestDiastolic: vitals.first?.diastolicMmHg,
            latestSpo2: vitals.first?.spo2Percent,
            averageSteps: avgSteps,
            averageCalories: avgCal,
            averageFiberGrams: avgFiber,
            averageVeggieServings: avgVeggies,
            mealsLoggedCount: weekMeals.count,
            workoutsCount: weekWorkouts.count,
            workoutMinutes: workoutMins,
            averageSleepHours: avgSleep,
            averageRemPercent: avgRem,
            sleepLogsCount: weekSleep.count,
            meditationMinutes: medMinutes,
            meditationSessions: weekMeditations.count,
            averageMood: avgMood,
            moodEntriesCount: weekMoods.count,
            skincareCompletedSessions: weekSkincare,
            articlesReadCount: readArticles,
            outfitsLoggedCount: weekOutfits,
            treeStageTitle: treeSnapshot.stage.title,
            weeklySapEarned: treeSnapshot.weekSap
        )
    }
}

private struct PDFReportPreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    let record: WeeklyReportRecord

    var body: some View {
        let url = SecureFileStore.fileURL(forRelativePath: record.pdfRelativePath)
        NavigationStack {
            Group {
                if let data = try? Data(contentsOf: url), let doc = PDFDocument(data: data) {
                    PDFKitRepresentedView(document: doc)
                } else {
                    Text("Impossibile caricare il PDF.")
                        .foregroundStyle(AlbaTheme.textSecondary)
                }
            }
            .navigationTitle("Protocollo PDF")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Chiudi") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    if FileManager.default.fileExists(atPath: url.path) {
                        ShareLink(item: url) {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }
}

private struct PDFKitRepresentedView: UIViewRepresentable {
    let document: PDFDocument

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.document = document
        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        uiView.document = document
    }
}

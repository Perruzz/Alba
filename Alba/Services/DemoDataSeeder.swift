import Foundation
import SwiftData

@MainActor
enum DemoDataSeeder {
    static func seedCulturalArticlesIfNeeded(in context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<CulturalArticle>())) ?? []
        let existingSlugs = Set(existing.map(\.slug))
        var insertedAny = false
        for seed in LearningCatalog.seedArticles where !existingSlugs.contains(seed.slug) {
            let article = CulturalArticle(
                slug: seed.slug,
                title: seed.title,
                subtitle: seed.subtitle,
                category: seed.category,
                readingMinutes: seed.readingMinutes,
                sourceName: seed.sourceName,
                publishedAt: Date().addingDays(-Int.random(in: 0...10)),
                bodyParagraphs: seed.paragraphs,
                keyTakeaway: seed.keyTakeaway
            )
            context.insert(article)
            insertedAny = true
        }
        if insertedAny {
            try? context.save()
        }
    }

    static func populateDemoData(in context: ModelContext, profile: UserProfile) {
        clearUserActivityData(in: context, keepProfile: true)
        seedCulturalArticlesIfNeeded(in: context)

        let now = Date()
        let sex = profile.sex
        let baseWeight = sex == .uomo ? 77.2 : 61.8

        // 1. Misurazioni antropometriche (14 giorni)
        for dayOffset in stride(from: 13, through: 0, by: -3) {
            let d = now.addingDays(-dayOffset)
            let progress = Double(13 - dayOffset) / 13.0
            let weight = baseWeight - progress * 0.9
            let waist = (sex == .uomo ? 86.0 : 72.5) - progress * 1.1
            let hip = sex == .uomo ? 98.0 : 95.5
            let bf = (sex == .uomo ? 19.2 : 25.0) - progress * 0.7
            let m = BodyMeasurement(
                date: d,
                weightKg: (weight * 10).rounded() / 10,
                waistCm: (waist * 10).rounded() / 10,
                hipCm: hip,
                armCm: sex == .uomo ? 33.5 : 27.2,
                thighCm: sex == .uomo ? 56.0 : 54.2,
                bodyFatPercent: (bf * 10).rounded() / 10,
                leanMassPercent: ((100 - bf) * 10).rounded() / 10,
                notes: dayOffset == 0 ? "Rilevazione mattutina a digiuno" : ""
            )
            context.insert(m)
        }

        // 2. Referti ematochimici completi su tutte le 9 aree
        let recentReportDate = now.addingDays(-18)
        let recentReport = LabReport(
            title: "Check-up Completo Autunno",
            date: recentReportDate,
            sourceType: .pdf,
            laboratoryName: "Centro Diagnostico Sant'Ambrogio",
            notes: "Prelievo mattutino a digiuno"
        )
        context.insert(recentReport)

        let demoLabValues: [(String, Double)] = [
            ("colesterolo_totale", 188),
            ("colesterolo_hdl", sex == .uomo ? 52 : 62),
            ("colesterolo_ldl", 122), // leggermente alto per mostrare suggerimenti concreti
            ("trigliceridi", 94),
            ("omocisteina", 8.4),
            ("glicemia", 89),
            ("hba1c", 5.2),
            ("insulina", 6.8),
            ("tsh", 1.95),
            ("ft3", 3.1),
            ("ft4", 1.18),
            ("cortisolo", 14.2),
            ("testosterone_estradiolo", sex == .uomo ? 5.9 : 112.0),
            ("prolattina", 11.4),
            ("dhea_s", sex == .uomo ? 245 : 168),
            ("vitamina_d", 24), // bassa -> mostra consiglio + prodotti
            ("vitamina_b12", 420),
            ("folati", 8.6),
            ("ferritina", sex == .uomo ? 92 : 34),
            ("sideremia", 98),
            ("magnesio", 2.0),
            ("ast_got", 21),
            ("alt_gpt", 19),
            ("gamma_gt", 17),
            ("bilirubina_totale", 0.72),
            ("emoglobina", sex == .uomo ? 14.8 : 13.1),
            ("globuli_rossi", sex == .uomo ? 5.0 : 4.5),
            ("globuli_bianchi", 6.1),
            ("piastrine", 238),
            ("pcr", 1.1),
            ("ves", 7),
            ("neutrofili_pct", 55),
            ("creatinina", sex == .uomo ? 0.96 : 0.78),
            ("egfr", 104),
            ("azotemia", 30),
            ("acido_urico", sex == .uomo ? 5.1 : 4.1)
        ]

        for (key, value) in demoLabValues {
            if let def = LabReferenceCatalog.marker(forKey: key) {
                let res = LabResult(
                    markerKey: key,
                    displayName: def.displayName,
                    category: def.category,
                    value: value,
                    unit: def.unit,
                    recordedAt: recentReportDate,
                    report: recentReport
                )
                context.insert(res)
            }
        }

        // Secondo referto precedente (per mostrare il grafico storico)
        let oldReportDate = now.addingDays(-120)
        let oldReport = LabReport(
            title: "Controllo Estivo",
            date: oldReportDate,
            sourceType: .manual,
            laboratoryName: "Laboratorio Analisi Città"
        )
        context.insert(oldReport)
        for (key, value) in [("colesterolo_ldl", 131.0), ("vitamina_d", 21.0), ("glicemia", 92.0), ("ferritina", sex == .uomo ? 84.0 : 28.0)] {
            if let def = LabReferenceCatalog.marker(forKey: key) {
                context.insert(LabResult(markerKey: key, displayName: def.displayName, category: def.category, value: value, unit: def.unit, recordedAt: oldReportDate, report: oldReport))
            }
        }

        // 3. Parametri vitali, passi, pasti, sonno (ultimi 7 giorni)
        let sampleSteps = [6850, 8420, 9120, 7300, 10240, 7950, 6420]
        let sampleSleepHours = [7.1, 7.6, 6.8, 7.9, 7.4, 8.1, 7.5]
        let sampleMoods: [(Int, MoodTag, String, String)] = [
            (4, .sereno, "Camminata mattutina nel parco prima di iniziare a lavorare.", "Mi sento centrata e con buon ritmo."),
            (3, .concentrato, "Giornata piena di riunioni ma gestita con pause brevi.", "Un po' di stanchezza agli occhi a fine serata."),
            (2, .stanco, "Poche ore di sonno e scadenze ravvicinate.", "Ho bisogno di alleggerire la sera."),
            (4, .grato, "Cena tranquilla e telefonata con un'amica cara.", "Il dialogo calma sempre i pensieri."),
            (5, .ispirato, "Visita a una mostra fotografica e micro-workout yoga.", "Energia chiara e creatività alta.")
        ]

        for i in 0..<7 {
            let day = now.addingDays(-(6 - i))
            let steps = sampleSteps[i]
            context.insert(DailyActivityRecord(
                date: day,
                steps: steps,
                distanceMeters: HealthCalculator.estimatedDistanceMeters(steps: steps, sex: sex),
                source: "demo"
            ))

            if i % 2 == 0 {
                context.insert(VitalSignEntry(
                    recordedAt: day.addingTimeInterval(8 * 3600),
                    systolicMmHg: 116 + (i % 3) * 2,
                    diastolicMmHg: 74 + (i % 2) * 2,
                    spo2Percent: 98.0,
                    heartRateBPM: 63 + (i % 4),
                    notes: "Misurazione mattutina a riposo"
                ))
            }

            let hours = sampleSleepHours[i]
            let totalMin = Int((hours * 60).rounded())
            let remMin = Int((Double(totalMin) * 0.22).rounded())
            let deepMin = Int((Double(totalMin) * 0.19).rounded())
            let lightMin = max(60, totalMin - remMin - deepMin)
            let wakeDate = Calendar.current.date(bySettingHour: 7, minute: 15, second: 0, of: day) ?? day
            let bedDate = wakeDate.addingTimeInterval(-TimeInterval((totalMin + 18) * 60))
            context.insert(SleepRecord(
                date: day,
                bedTime: bedDate,
                wakeTime: wakeDate,
                totalMinutes: totalMin,
                remMinutes: remMin,
                deepMinutes: deepMin,
                lightMinutes: lightMin,
                awakeMinutes: 18,
                perceivedQuality: hours >= 7.5 ? 4 : 3,
                morningEnergy: hours >= 7.5 ? 4 : 3,
                source: "demo"
            ))
        }

        // Pasti di oggi & ieri
        context.insert(MealEntry(
            date: now.startOfDay.addingTimeInterval(8 * 3600 + 1800),
            mealType: .colazione,
            title: "Yogurt greco Fage Total con fiocchi d'avena Alce Nero e mirtilli",
            ingredientsSummary: "Fage Total 2%, Avena Alce Nero 40g, Mirtilli Sant'Orsola, Noci Ventura",
            calories: 380,
            carbsGrams: 39,
            fatGrams: 13,
            proteinGrams: 24,
            fiberGrams: 7.4,
            veggieServings: 0.5,
            feedbackLabel: "In equilibrio",
            suggestedAlternatives: "Ottimo avvio ricco di proteine e fibre beta-glucani.",
            recognizedByAI: false
        ))
        context.insert(MealEntry(
            date: now.startOfDay.addingTimeInterval(13 * 3600),
            mealType: .pranzo,
            title: "Riso Venere con salmone al naturale e zucchine grigliate",
            ingredientsSummary: "Riso Scotti Venere 80g, Salmone Rio Mare Natura, Zucchine, Olio EVO Monini Bios",
            calories: 565,
            carbsGrams: 58,
            fatGrams: 18,
            proteinGrams: 32,
            fiberGrams: 7.8,
            veggieServings: 2.0,
            feedbackLabel: "In equilibrio",
            suggestedAlternatives: "Completa la giornata con verdura cruda a cena.",
            recognizedByAI: true
        ))

        // Workout logs
        context.insert(WorkoutLog(date: now.addingDays(-4), routineId: "risveglio_schiena_yoga", title: "Risveglio Dolcissimo della Schiena", category: .yoga, durationSeconds: 380, estimatedCalories: 32, perceivedEffort: 2))
        context.insert(WorkoutLog(date: now.addingDays(-2), routineId: "pilates_core_ufficio", title: "Core & Stabilità tra due Call", category: .pilates, durationSeconds: 380, estimatedCalories: 46, perceivedEffort: 3))
        context.insert(WorkoutLog(date: now.addingDays(-1), routineId: "tonificazione_dolce_totale", title: "Tonificazione Dolce Total Body", category: .tonificazioneDolce, durationSeconds: 400, estimatedCalories: 54, perceivedEffort: 3))

        // Meditazioni & Diario emotivo
        context.insert(MeditationSessionLog(date: now.addingDays(-3), meditationId: "respiro_alba", title: "Respiro dell'Alba", durationMinutes: 5, soundscape: .ventoFoglie, moodBefore: 3, moodAfter: 4))
        context.insert(MeditationSessionLog(date: now.addingDays(-1), meditationId: "quiete_autunnale", title: "Quiete sotto le Foglie", durationMinutes: 7, soundscape: .pioggiaCalda, moodBefore: 3, moodAfter: 5))

        for (idx, item) in sampleMoods.enumerated() {
            let entryDate = now.addingDays(-(4 - idx)).addingTimeInterval(20 * 3600)
            context.insert(MoodJournalEntry(
                date: entryDate,
                moodLevel: item.0,
                moodTag: item.1,
                eventsText: item.2,
                thoughtsText: item.3,
                aiReflection: "Alba nota come i momenti di cammino e ascolto lento migliorino sensibilmente il tuo equilibrio serale.",
                aiActionTip: "Custodisci 10 minuti di luce naturale e respiro anche domani."
            ))
        }

        // Skincare
        context.insert(SkincareCompletionLog(date: now, period: .mattina, completedStepIds: ["am_1_clean", "am_2_serum", "am_3_moist", "am_4_spf"], totalSteps: 4))
        context.insert(SkincareCompletionLog(date: now.addingDays(-1), period: .sera, completedStepIds: ["pm_1_remove", "pm_2_clean", "pm_3_treat", "pm_4_barrier"], totalSteps: 4))

        // Calendario Medico
        context.insert(MedicalAppointment(
            title: "Controllo Endocrinologico & Vitamina D",
            specialistName: "Dr.ssa Chiara Ferri",
            location: "Poliambulatorio San Marco",
            scheduledAt: now.addingDays(6).startOfDay.addingTimeInterval(10 * 3600 + 1800),
            category: .visitaSpecialistica,
            preparationNotes: "Portare il referto completo d'autunno e storico integratori."
        ))
        context.insert(MedicalAppointment(
            title: "Igiene dentale semestrale",
            specialistName: "Dr. Marco Bellini",
            location: "Studio Odontoiatrico Centro",
            scheduledAt: now.addingDays(19).startOfDay.addingTimeInterval(16 * 3600),
            category: .dentistaOculista,
            preparationNotes: "Nessuna preparazione richiesta."
        ))
        context.insert(MedicalAppointment(
            title: "Prelievo controllo lipidi & Vit. D",
            specialistName: "Punto Prelievi Sant'Ambrogio",
            location: "Via Carducci 14",
            scheduledAt: now.addingDays(-18).startOfDay.addingTimeInterval(8 * 3600),
            category: .esamiSangue,
            preparationNotes: "Digiuno da almeno 8 ore.",
            isCompleted: true
        ))

        // Outfit
        context.insert(OutfitEntry(
            date: now.addingDays(-1),
            title: "Maglia avena merino & pantalone nocciola",
            mood: .accogliente,
            context: .ufficio,
            season: .autunno,
            itemsSummary: "Maglione Uniqlo Merino crema, pantalone Massimo Dutti nocciola, sneaker Veja Campo",
            paletteHexes: ["#F6F1E9", "#A68A73", "#8FA98F"],
            confidenceScore: 5,
            notes: "Caldo, traspirante e ordinato per tutta la giornata."
        ))

        // Eventi linfa per arrivare allo stadio "Chioma Rigogliosa" (465 punti)
        let sapSeed: [(Int, SapAction, Int)] = [
            (-12, .labRecorded, 45),
            (-10, .workoutCompleted, 45),
            (-9, .sleepLogged, 35),
            (-8, .meditationCompleted, 40),
            (-7, .stepsGoal, 45),
            (-6, .mealLogged, 35),
            (-5, .moodJournaled, 35),
            (-4, .workoutCompleted, 45),
            (-3, .meditationCompleted, 35),
            (-2, .skincareStep, 30),
            (-1, .sleepLogged, 30),
            (0, .mealLogged, 25),
            (0, .skincareStep, 20)
        ]
        for (offset, action, pts) in sapSeed {
            context.insert(SapEvent(date: now.addingDays(offset), action: action, points: pts, note: action.displayTitle))
        }

        // Report PDF settimanale pre-generato
        let snapshot = WeeklyInputSnapshot(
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
            latestWeightKg: baseWeight - 0.9,
            previousWeightKg: baseWeight,
            latestWaistCm: (sex == .uomo ? 84.9 : 71.4),
            latestBodyFatPercent: (sex == .uomo ? 18.5 : 24.3),
            outOfRangeMarkers: [
                ("Colesterolo LDL", 122, "mg/dL", .high, LabReferenceCatalog.advice(for: "colesterolo_ldl", status: .high), ["Pasta di lenticchie Barilla Legumi", "Tè verde Pukka"]),
                ("Vitamina D (25-OH)", 24, "ng/mL", .low, LabReferenceCatalog.advice(for: "vitamina_d", status: .low), ["Vitamina D3 Solgar", "Salmone Rio Mare Natura"])
            ],
            totalLabMarkersCount: 36,
            latestSystolic: 118,
            latestDiastolic: 74,
            latestSpo2: 98,
            averageSteps: 8043,
            averageCalories: 1740,
            averageFiberGrams: 27,
            averageVeggieServings: 3.5,
            mealsLoggedCount: 9,
            workoutsCount: 3,
            workoutMinutes: 19,
            averageSleepHours: 7.5,
            averageRemPercent: 22.0,
            sleepLogsCount: 7,
            meditationMinutes: 12,
            meditationSessions: 2,
            averageMood: 3.6,
            moodEntriesCount: 5,
            skincareCompletedSessions: 4,
            articlesReadCount: 2,
            outfitsLoggedCount: 1,
            treeStageTitle: TreeStage.chiomaRigogliosa.title,
            weeklySapEarned: 295
        )
        let protocolData = WeeklyProtocolEngine.buildProtocol(from: snapshot, referenceDate: now.addingDays(-1))
        let pdfData = WeeklyPDFRenderer.renderPDF(protocolData: protocolData)
        if let relPath = try? SecureFileStore.saveData(pdfData, subfolder: .weeklyPDFs, fileName: "Alba_Protocollo_Demo.pdf") {
            let encoded = try? JSONEncoder().encode(protocolData)
            context.insert(WeeklyReportRecord(
                generatedAt: now.addingDays(-1),
                weekStart: protocolData.weekStart,
                weekEnd: protocolData.weekEnd,
                balanceScore: protocolData.overallBalanceScore,
                summaryHeadline: protocolData.headline,
                pdfRelativePath: relPath,
                jsonSnapshotData: encoded
            ))
        }

        profile.demoModeEnabled = true
        try? context.save()
    }

    static func clearUserActivityData(in context: ModelContext, keepProfile: Bool = true) {
        deleteAll(BodyMeasurement.self, in: context)
        deleteAll(LabReport.self, in: context)
        deleteAll(LabResult.self, in: context)
        deleteAll(VitalSignEntry.self, in: context)
        deleteAll(DailyActivityRecord.self, in: context)
        deleteAll(MealEntry.self, in: context)
        deleteAll(WorkoutLog.self, in: context)
        deleteAll(MeditationSessionLog.self, in: context)
        deleteAll(MoodJournalEntry.self, in: context)
        deleteAll(SkincareCompletionLog.self, in: context)
        deleteAll(SleepRecord.self, in: context)
        deleteAll(MedicalAppointment.self, in: context)
        deleteAll(OutfitEntry.self, in: context)
        deleteAll(SapEvent.self, in: context)
        deleteAll(WeeklyReportRecord.self, in: context)
        if !keepProfile {
            deleteAll(UserProfile.self, in: context)
            deleteAll(CulturalArticle.self, in: context)
            deleteAll(RSSFeedSource.self, in: context)
        }
        SecureFileStore.deleteAllStoredFiles()
        try? context.save()
    }

    private static func deleteAll<T: PersistentModel>(_ type: T.Type, in context: ModelContext) {
        let items = (try? context.fetch(FetchDescriptor<T>())) ?? []
        for item in items {
            context.delete(item)
        }
    }
}

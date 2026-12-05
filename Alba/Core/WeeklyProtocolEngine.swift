import Foundation

struct WeeklyDomainSection: Identifiable, Codable, Sendable, Equatable {
    var id: String { areaTitle }
    let areaTitle: String
    let iconName: String
    let score: Int // 0...100
    let currentState: String
    let progressNote: String
    let focusToImprove: String
    let nextWeekPlan: String
    let exampleProducts: [String]
}

struct WeeklyProtocolData: Codable, Sendable, Equatable {
    let generatedAt: Date
    let weekStart: Date
    let weekEnd: Date
    let userName: String
    let sex: BiologicalSex
    let overallBalanceScore: Int
    let headline: String
    let treeStageTitle: String
    let weeklySapEarned: Int
    let sections: [WeeklyDomainSection]
}

struct WeeklyInputSnapshot: Sendable {
    let userName: String
    let sex: BiologicalSex
    let ageYears: Int
    let heightCm: Double
    let activityLevel: ActivityLevel
    let goal: WellnessGoal
    let dailyStepsGoal: Int
    let dailySleepGoalHours: Double
    let skinType: SkinType
    let workEnvironment: WorkEnvironment
    let skinConditions: [SkinCondition]

    let latestWeightKg: Double
    let previousWeightKg: Double?
    let latestWaistCm: Double
    let latestBodyFatPercent: Double

    let outOfRangeMarkers: [(name: String, value: Double, unit: String, status: LabValueStatus, advice: String, products: [String])]
    let totalLabMarkersCount: Int
    let latestSystolic: Int?
    let latestDiastolic: Int?
    let latestSpo2: Double?

    let averageSteps: Int
    let averageCalories: Double
    let averageFiberGrams: Double
    let averageVeggieServings: Double
    let mealsLoggedCount: Int

    let workoutsCount: Int
    let workoutMinutes: Int

    let averageSleepHours: Double
    let averageRemPercent: Double
    let sleepLogsCount: Int

    let meditationMinutes: Int
    let meditationSessions: Int
    let averageMood: Double
    let moodEntriesCount: Int

    let skincareCompletedSessions: Int
    let articlesReadCount: Int
    let outfitsLoggedCount: Int

    let treeStageTitle: String
    let weeklySapEarned: Int
}

enum WeeklyProtocolEngine {
    static func buildProtocol(
        from input: WeeklyInputSnapshot,
        referenceDate: Date = Date()
    ) -> WeeklyProtocolData {
        let interval = referenceDate.currentWeekInterval
        let targets = HealthCalculator.dailyNutritionTargets(
            sex: input.sex,
            weightKg: input.latestWeightKg,
            heightCm: input.heightCm,
            ageYears: input.ageYears,
            activityLevel: input.activityLevel,
            goal: input.goal
        )
        let bmi = HealthCalculator.bmi(weightKg: input.latestWeightKg, heightCm: input.heightCm)
        let bmiCat = HealthCalculator.bmiCategory(bmi: bmi).rawValue

        // 1. Antropometria & Esami
        let weightDeltaText: String
        if let prev = input.previousWeightKg {
            let diff = input.latestWeightKg - prev
            let sign = diff >= 0 ? "+" : ""
            weightDeltaText = String(format: "Variazione peso recente: %@%.1f kg.", sign, diff)
        } else {
            weightDeltaText = "Prima rilevazione registrata questa settimana."
        }

        let labSummaryText: String
        let labProducts: [String]
        let labScore: Int
        if input.totalLabMarkersCount == 0 {
            labSummaryText = "Nessun referto ematochimico inserito finora."
            labProducts = ["Olio EVO Monini Bios", "Acqua oligominerale Lauretana"]
            labScore = 72
        } else if input.outOfRangeMarkers.isEmpty {
            labSummaryText = "Tutti i \(input.totalLabMarkersCount) biomarcatori risultano nel range ottimale per \(input.sex.label)."
            labProducts = ["Salmone Rio Mare Natura", "Noci Ventura", "Fiocchi d'avena Alce Nero"]
            labScore = 94
        } else {
            let names = input.outOfRangeMarkers.prefix(3).map { "\($0.name) (\($0.status.label.lowercased()))" }.joined(separator: ", ")
            labSummaryText = "\(input.outOfRangeMarkers.count) parametri richiedono attenzione: \(names)."
            labProducts = Array(Set(input.outOfRangeMarkers.flatMap(\.products))).prefix(4).map { $0 }
            labScore = max(48, 92 - input.outOfRangeMarkers.count * 9)
        }

        let vitalsText: String
        if let sys = input.latestSystolic, let dia = input.latestDiastolic, let spo2 = input.latestSpo2 {
            vitalsText = "Pressione \(sys)/\(dia) mmHg, SpO2 \(Int(spo2.rounded()))%."
        } else {
            vitalsText = "Parametri vitali non ancora aggiornati questa settimana."
        }

        let healthSection = WeeklyDomainSection(
            areaTitle: "Corpo, Esami & Parametri Vitali",
            iconName: "heart.text.square.fill",
            score: labScore,
            currentState: String(format: "Peso %.1f kg (BMI %.1f · %@), girovita %.0f cm. %@", input.latestWeightKg, bmi, bmiCat, input.latestWaistCm, vitalsText),
            progressNote: "\(weightDeltaText) \(labSummaryText)",
            focusToImprove: input.outOfRangeMarkers.first?.advice ?? "Mantieni regolari le rilevazioni di peso, pressione e controlli periodici.",
            nextWeekPlan: "Registra almeno 1 pesata mattutina a digiuno, 2 rilevazioni di pressione/SpO2 e applica le attenzioni alimentari sui parametri fuori soglia.",
            exampleProducts: labProducts
        )

        // 2. Movimento & Nutrizione
        let stepsRatio = min(1.2, Double(input.averageSteps) / Double(max(1, input.dailyStepsGoal)))
        let fiberTarget = targets.fiberGrams
        let nutritionScore = Int(min(100, max(35, stepsRatio * 48 + min(1.0, input.averageFiberGrams / fiberTarget) * 32 + (input.mealsLoggedCount >= 5 ? 20 : Double(input.mealsLoggedCount) * 4))))

        let nutritionSection = WeeklyDomainSection(
            areaTitle: "Passi, Movimento & Alimentazione",
            iconName: "fork.knife.circle.fill",
            score: nutritionScore,
            currentState: "Media \(input.averageSteps) passi/giorno (target \(input.dailyStepsGoal)), \(Int(input.averageCalories.rounded())) kcal/die, fibre \(Int(input.averageFiberGrams.rounded())) g, \(String(format: "%.1f", input.averageVeggieServings)) porzioni verdure.",
            progressNote: input.mealsLoggedCount > 0 ? "Hai registrato \(input.mealsLoggedCount) pasti nella settimana mantenendo consapevolezza sul bilancio energetico (TDEE \(Int(targets.tdee)) kcal)." : "Inizia fotografando o inserendo almeno il pranzo per calibrare il bilancio calorico.",
            focusToImprove: input.averageFiberGrams < fiberTarget - 4 ? "Quota di fibre sotto il target (\(Int(fiberTarget)) g): aggiungi legumi e cereali integrali." : (input.averageSteps < input.dailyStepsGoal ? "Mancano circa \(max(0, input.dailyStepsGoal - input.averageSteps)) passi al giorno rispetto all'obiettivo." : "Ottimo ritmo quotidiano: cura idratazione e porzioni di verdura."),
            nextWeekPlan: "Inserisci 10 minuti di camminata dopo pranzo e almeno 2 porzioni di verdura a pasto principale per sostenere sazietà e glicemia.",
            exampleProducts: ["Yogurt greco Fage Total", "Pasta di lenticchie Barilla Legumi", "Pane segale Pema", "Olio EVO Monini Bios"]
        )

        // 3. Micro-Workout
        let workoutScore = min(100, 42 + input.workoutsCount * 14)
        let workoutSection = WeeklyDomainSection(
            areaTitle: "Attività Fisica & Micro-Workout",
            iconName: "figure.mind.and.body",
            score: workoutScore,
            currentState: "\(input.workoutsCount) sessioni completate (\(input.workoutMinutes) minuti totali).",
            progressNote: input.workoutsCount >= 3 ? "Ottima costanza con le sessioni brevi da 6–8 minuti: il corpo risponde meglio alla continuità che agli sforzi sporadici." : "Ogni micro-sessione da 6–8 minuti aiuta postura, tono ed energia.",
            focusToImprove: input.workoutsCount < 3 ? "Punta a 3–4 blocchi brevi nella prossima settimana incastrandoli al mattino o tra due impegni." : "Alterna giornate di tonificazione dolce a giornate di mobilità/yoga.",
            nextWeekPlan: "Programma 3 micro-workout da 7 minuti (es. lunedì tonificazione dolce, mercoledì pilates core, venerdì mobilità anche & collo).",
            exampleProducts: ["Tappetino antiscivolo Decathlon / Manduka", "Borraccia termica 24Bottles per idratazione pre/post"]
        )

        // 4. Sonno & Fase REM
        let remOk = input.averageRemPercent >= 18 && input.averageRemPercent <= 27
        let sleepScore = input.sleepLogsCount == 0 ? 55 : Int(min(100, max(40, (input.averageSleepHours / max(6.5, input.dailySleepGoalHours)) * 68 + (remOk ? 32 : 18))))
        let sleepSection = WeeklyDomainSection(
            areaTitle: "Sonno, Recupero & Fase REM",
            iconName: "moon.stars.fill",
            score: sleepScore,
            currentState: input.sleepLogsCount > 0 ? String(format: "Media %.1f ore/notte con %.0f%% di fase REM (%d notti tracciate).", input.averageSleepHours, input.averageRemPercent, input.sleepLogsCount) : "Nessuna notte tracciata in questa settimana.",
            progressNote: remOk ? "La quota REM è in linea con il recupero cognitivo ottimale (20–25%)." : "La fase REM beneficia di orari di risveglio costanti e riduzione schermi prima di dormire.",
            focusToImprove: input.averageSleepHours < input.dailySleepGoalHours ? "Anticipa di 20–30 minuti la disconnessione serale per avvicinarti a \(String(format: "%.1f", input.dailySleepGoalHours)) ore." : "Preserva la finestra di sonno costante anche nel weekend.",
            nextWeekPlan: "Luce naturale entro 20 min dal risveglio, niente caffeina dopo le 14:00 e routine yoga/respiro serale 3 volte a settimana.",
            exampleProducts: ["Infuso Pukka Night Time (camomilla/lavanda)", "Magnesio Supremo Natural Point"]
        )

        // 5. Meditazione, Mente, Skincare & Stile
        let mindScore = min(100, 45 + input.meditationSessions * 10 + input.moodEntriesCount * 7 + input.skincareCompletedSessions * 4 + input.articlesReadCount * 4 + input.outfitsLoggedCount * 3)
        let mindSection = WeeklyDomainSection(
            areaTitle: "Mente, Skincare, Cultura & Stile",
            iconName: "sparkles",
            score: mindScore,
            currentState: "\(input.meditationMinutes) min meditazione, \(input.moodEntriesCount) note emotive (umore medio \(String(format: "%.1f", input.averageMood))/5), \(input.skincareCompletedSessions) routine skincare, \(input.articlesReadCount) letture, \(input.outfitsLoggedCount) outfit.",
            progressNote: "La cura combinata di mente, pelle e immagine personale nutre il senso di continuità e autostima.",
            focusToImprove: input.moodEntriesCount < 3 ? "Dedica 2 minuti ogni sera al diario emotivo per cogliere i tuoi schemi di energia." : "Mantieni i piccoli rituali quotidiani senza trasformarli in obblighi.",
            nextWeekPlan: "Completa almeno 3 brevi meditazioni, segui la skincare AM/PM per pelle \(input.skinType.label.lowercased()) e concediti una lettura culturale di 4 minuti.",
            exampleProducts: ["CeraVe Detergente Idratante", "ISDIN Fusion Water SPF 50", "Maglia merino Uniqlo / COS"]
        )

        let sections = [healthSection, nutritionSection, workoutSection, sleepSection, mindSection]
        let overall = Int((Double(sections.reduce(0) { $0 + $1.score }) / Double(sections.count)).rounded())

        let headline: String
        if overall >= 82 {
            headline = "Settimana luminosa: il tuo equilibrio mente-corpo è solido e armonico."
        } else if overall >= 65 {
            headline = "Buon passo costante: piccoli aggiustamenti mirati porteranno ancora più energia."
        } else {
            headline = "Settimana di semina gentile: riparti da due gesti semplici e sostenibili."
        }

        return WeeklyProtocolData(
            generatedAt: referenceDate,
            weekStart: interval.start,
            weekEnd: interval.end,
            userName: input.userName,
            sex: input.sex,
            overallBalanceScore: overall,
            headline: headline,
            treeStageTitle: input.treeStageTitle,
            weeklySapEarned: input.weeklySapEarned,
            sections: sections
        )
    }
}

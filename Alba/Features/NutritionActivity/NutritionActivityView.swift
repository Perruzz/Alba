import Charts
import SwiftData
import SwiftUI

struct NutritionActivityView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @Query private var profiles: [UserProfile]
    @Query(sort: \BodyMeasurement.date, order: .reverse) private var measurements: [BodyMeasurement]
    @Query(sort: \DailyActivityRecord.date, order: .reverse) private var activities: [DailyActivityRecord]
    @Query(sort: \MealEntry.date, order: .reverse) private var meals: [MealEntry]

    @State private var showAddMeal = false
    @State private var showStepsEditor = false
    @State private var manualStepsText = "8000"
    @State private var syncStatusText = ""

    private var profile: UserProfile { profiles.first ?? UserProfile() }
    private var currentWeight: Double { measurements.first?.weightKg ?? (profile.sex == .uomo ? 76 : 62) }

    private var targets: DailyNutritionTargets {
        HealthCalculator.dailyNutritionTargets(
            sex: profile.sex,
            weightKg: currentWeight,
            heightCm: profile.heightCm,
            ageYears: profile.ageYears,
            activityLevel: profile.activityLevel,
            goal: profile.goal
        )
    }

    private var todayActivity: DailyActivityRecord? {
        activities.first { Calendar.current.isDateInToday($0.date) }
    }

    private var todayMeals: [MealEntry] {
        meals.filter { Calendar.current.isDateInToday($0.date) }
    }

    private var totalCalories: Double { todayMeals.reduce(0) { $0 + $1.calories } }
    private var totalCarbs: Double { todayMeals.reduce(0) { $0 + $1.carbsGrams } }
    private var totalFat: Double { todayMeals.reduce(0) { $0 + $1.fatGrams } }
    private var totalProtein: Double { todayMeals.reduce(0) { $0 + $1.proteinGrams } }
    private var totalFiber: Double { todayMeals.reduce(0) { $0 + $1.fiberGrams } }
    private var totalVeggies: Double { todayMeals.reduce(0) { $0 + $1.veggieServings } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                stepsSectionCard
                nutritionDashboardCard
                todayMealsSection
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Passi & Alimentazione")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddMeal = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                }
            }
        }
        .sheet(isPresented: $showAddMeal) {
            AddMealSheet(consumedCaloriesToday: totalCalories, targets: targets)
        }
        .sheet(isPresented: $showStepsEditor) {
            NavigationStack {
                Form {
                    Section("Passi di oggi") {
                        TextField("Numero passi", text: $manualStepsText)
                            .keyboardType(.numberPad)
                        if let parsed = Int(manualStepsText) {
                            let meters = HealthCalculator.estimatedDistanceMeters(steps: parsed, sex: profile.sex)
                            Text("Distanza stimata: \(String(format: "%.2f", meters / 1000)) km (\(Int(meters)) m)")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                    }
                }
                .navigationTitle("Aggiorna Passi")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Annulla") { showStepsEditor = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Salva") {
                            saveManualSteps()
                            showStepsEditor = false
                        }
                    }
                }
            }
        }
    }

    private var stepsSectionCard: some View {
        let steps = todayActivity?.steps ?? 0
        let distMeters = todayActivity?.distanceMeters ?? 0
        let ratio = min(1.0, Double(steps) / Double(max(1, profile.dailyStepsGoal)))

        return AlbaCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 16) {
                    AlbaProgressRing(
                        progress: ratio,
                        lineWidth: 10,
                        size: 84,
                        tint: AlbaTheme.accentPrimaryDeep,
                        valueText: "\(Int((ratio * 100).rounded()))%",
                        labelText: "target"
                    )
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Movimento Quotidiano")
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Text("\(steps) passi · \(String(format: "%.2f", distMeters / 1000)) km (\(Int(distMeters)) m)")
                            .font(AlbaTypography.metricSmall)
                            .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                        Text("Obiettivo giornaliero: \(profile.dailyStepsGoal) passi")
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textSecondary)
                    }
                }

                HStack(spacing: 10) {
                    AlbaSecondaryButton(title: "Inserisci passi", icon: "pencil", isFullWidth: true) {
                        manualStepsText = "\(max(steps, 6000))"
                        showStepsEditor = true
                    }
                    AlbaSecondaryButton(title: "Apple Salute", icon: "heart.fill", isFullWidth: true) {
                        syncFromHealthKit()
                    }
                }

                if !syncStatusText.isEmpty {
                    Text(syncStatusText)
                        .font(AlbaTypography.micro)
                        .foregroundStyle(AlbaTheme.textSecondary)
                }

                if activities.count >= 2 {
                    Chart(activities.prefix(7).reversed()) { item in
                        BarMark(
                            x: .value("Giorno", item.date.italianWeekdayShort),
                            y: .value("Passi", item.steps)
                        )
                        .foregroundStyle(item.steps >= profile.dailyStepsGoal ? AlbaTheme.accentPrimaryDeep : AlbaTheme.accentSecondary)
                        .cornerRadius(6)
                    }
                    .frame(height: 115)
                }
            }
        }
    }

    private var nutritionDashboardCard: some View {
        let calRatio = min(1.0, totalCalories / max(1, targets.targetCalories))
        return AlbaCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Diario Alimentare Smart")
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Text("Fabbisogno stimato: \(Int(targets.targetCalories)) kcal (TDEE \(Int(targets.tdee)))")
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textSecondary)
                    }
                    Spacer()
                    AlbaProgressRing(
                        progress: calRatio,
                        lineWidth: 9,
                        size: 72,
                        tint: totalCalories > targets.targetCalories * 1.1 ? AlbaTheme.statusAlert : AlbaTheme.accentWarm,
                        valueText: "\(Int(totalCalories))",
                        labelText: "kcal"
                    )
                }

                AlbaMacroBar(title: "Carboidrati", value: totalCarbs, target: targets.carbsGrams, unit: "g", tint: AlbaTheme.accentSecondary)
                AlbaMacroBar(title: "Proteine", value: totalProtein, target: targets.proteinGrams, unit: "g", tint: AlbaTheme.accentPrimaryDeep)
                AlbaMacroBar(title: "Grassi", value: totalFat, target: targets.fatGrams, unit: "g", tint: AlbaTheme.accentWarm)
                AlbaMacroBar(title: "Fibre", value: totalFiber, target: targets.fiberGrams, unit: "g", tint: AlbaTheme.statusOptimal)
                AlbaMacroBar(title: "Porzioni di verdure", value: totalVeggies, target: targets.veggieServings, unit: "porz.", tint: AlbaTheme.accentPrimary)

                AlbaPrimaryButton(title: "Aggiungi piatto (Foto AI o Manuale)", icon: "camera.fill") {
                    showAddMeal = true
                }
            }
        }
    }

    private var todayMealsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            AlbaSectionHeader(title: "Pasti di oggi", subtitle: "\(todayMeals.count) registrati")

            if todayMeals.isEmpty {
                AlbaEmptyStateView(
                    icon: "fork.knife",
                    title: "Nessun pasto registrato oggi",
                    message: "Fotografa un piatto o componilo dal catalogo per ricevere feedback immediato su macro e fibre.",
                    buttonTitle: "Registra il primo piatto"
                ) {
                    showAddMeal = true
                }
            } else {
                ForEach(todayMeals) { meal in
                    AlbaCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(alignment: .top) {
                                if let image = SecureFileStore.loadImage(forRelativePath: meal.photoRelativePath) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 56, height: 56)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack {
                                        Label(meal.mealType.label, systemImage: meal.mealType.icon)
                                            .font(AlbaTypography.micro.weight(.semibold))
                                            .foregroundStyle(AlbaTheme.accentSecondary)
                                        Spacer()
                                        AlbaStatusBadge(
                                            text: meal.feedbackLabel.isEmpty ? "Registrato" : meal.feedbackLabel,
                                            tone: toneForFeedback(meal.feedbackLabel)
                                        )
                                    }
                                    Text(meal.title)
                                        .font(AlbaTypography.cardTitle)
                                        .foregroundStyle(AlbaTheme.textPrimary)
                                    Text(meal.ingredientsSummary)
                                        .font(AlbaTypography.micro)
                                        .foregroundStyle(AlbaTheme.textSecondary)
                                }
                            }

                            Text("\(Int(meal.calories)) kcal · C \(Int(meal.carbsGrams))g · P \(Int(meal.proteinGrams))g · G \(Int(meal.fatGrams))g · Fibre \(String(format: "%.1f", meal.fiberGrams))g · Verdure \(String(format: "%.1f", meal.veggieServings))")
                                .font(AlbaTypography.micro)
                                .foregroundStyle(AlbaTheme.textPrimary)

                            if !meal.suggestedAlternatives.isEmpty {
                                Text("Consiglio pratico: \(meal.suggestedAlternatives)")
                                    .font(AlbaTypography.caption)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                                    .padding(9)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(AlbaTheme.surfaceSecondary.opacity(0.6))
                                    )
                            }
                        }
                    }
                }
            }
        }
    }

    private func toneForFeedback(_ label: String) -> AlbaStatusBadge.Tone {
        if label == "In equilibrio" { return .optimal }
        if label.contains("Oltre") { return .alert }
        return .warning
    }

    private func saveManualSteps() {
        guard let steps = Int(manualStepsText), steps >= 0 else { return }
        let dist = HealthCalculator.estimatedDistanceMeters(steps: steps, sex: profile.sex)
        if let existing = todayActivity {
            existing.steps = steps
            existing.distanceMeters = dist
            existing.sourceRaw = "manual"
            try? modelContext.save()
        } else {
            modelContext.insert(DailyActivityRecord(date: Date(), steps: steps, distanceMeters: dist, source: "manual"))
        }
        if steps >= profile.dailyStepsGoal {
            progressManager.awardSap(action: .stepsGoal, note: "Obiettivo \(steps) passi raggiunto", in: modelContext)
        } else {
            progressManager.awardSap(action: .stepsGoal, points: 10, note: "Movimento aggiornato (\(steps) passi)", in: modelContext)
        }
    }

    private func syncFromHealthKit() {
        Task {
            let authorized = await HealthKitService.shared.requestAuthorization()
            guard authorized else {
                await MainActor.run {
                    syncStatusText = "Apple Salute non disponibile o non autorizzato: usa l'inserimento manuale."
                }
                return
            }
            if let result = await HealthKitService.shared.fetchTodayStepsAndDistance() {
                await MainActor.run {
                    if let existing = todayActivity {
                        existing.steps = result.steps
                        existing.distanceMeters = result.distanceMeters
                        existing.sourceRaw = "healthkit"
                        try? modelContext.save()
                    } else {
                        modelContext.insert(DailyActivityRecord(date: Date(), steps: result.steps, distanceMeters: result.distanceMeters, source: "healthkit"))
                    }
                    syncStatusText = "Sincronizzato da Apple Salute: \(result.steps) passi."
                    if result.steps >= profile.dailyStepsGoal {
                        progressManager.awardSap(action: .stepsGoal, note: "Passi da Apple Salute", in: modelContext)
                    }
                }
            } else {
                await MainActor.run {
                    syncStatusText = "Nessun dato passi presente oggi in Apple Salute."
                }
            }
        }
    }
}

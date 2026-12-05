import Charts
import SwiftData
import SwiftUI

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @Query private var profiles: [UserProfile]
    @Query(sort: \BodyMeasurement.date, order: .forward) private var measurements: [BodyMeasurement]

    @State private var showAddMeasurement = false
    @State private var showEditTargets = false
    @State private var selectedMetric: ChartMetric = .weight

    enum ChartMetric: String, CaseIterable, Identifiable {
        case weight = "Peso"
        case waist = "Vita"
        case bodyFat = "Grasso %"
        var id: String { rawValue }
    }

    private var profile: UserProfile { profiles.first ?? UserProfile() }
    private var latest: BodyMeasurement? { measurements.last }

    private var currentWeight: Double { latest?.weightKg ?? (profile.sex == .uomo ? 76 : 62) }
    private var currentWaist: Double { latest?.waistCm ?? (profile.sex == .uomo ? 84 : 72) }
    private var currentHip: Double { latest?.hipCm ?? (profile.sex == .uomo ? 97 : 95) }
    private var currentBodyFat: Double { latest?.bodyFatPercent ?? (profile.sex == .uomo ? 19 : 25) }
    private var currentLeanMass: Double { latest?.leanMassPercent ?? (100 - currentBodyFat) }

    private var bmi: Double {
        HealthCalculator.bmi(weightKg: currentWeight, heightCm: profile.heightCm)
    }

    private var nutritionTargets: DailyNutritionTargets {
        HealthCalculator.dailyNutritionTargets(
            sex: profile.sex,
            weightKg: currentWeight,
            heightCm: profile.heightCm,
            ageYears: profile.ageYears,
            activityLevel: profile.activityLevel,
            goal: profile.goal
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                profileSummaryCard
                metabolicKPIsCard
                measurementsGridCard
                chartCard
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Profilo & Corpo")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddMeasurement = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                }
            }
        }
        .sheet(isPresented: $showAddMeasurement) {
            AddMeasurementSheet(
                initialWeight: currentWeight,
                initialWaist: currentWaist,
                initialHip: currentHip,
                initialArm: latest?.armCm ?? 28,
                initialThigh: latest?.thighCm ?? 54,
                initialBodyFat: currentBodyFat
            ) { newMeasurement in
                modelContext.insert(newMeasurement)
                progressManager.awardSap(action: .labRecorded, points: 15, note: "Misure corporee aggiornate", in: modelContext)
            }
        }
        .sheet(isPresented: $showEditTargets) {
            EditProfileAndTargetsSheet(profile: profile)
        }
    }

    private var profileSummaryCard: some View {
        AlbaCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(profile.name)
                            .font(AlbaTypography.title)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Text("\(profile.sex.label) · \(profile.ageYears) anni · \(Int(profile.heightCm)) cm")
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textSecondary)
                    }
                    Spacer()
                    Button("Modifica") {
                        showEditTargets = true
                    }
                    .font(AlbaTypography.caption.weight(.semibold))
                    .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                }

                AlbaSegmentedControl(
                    options: BiologicalSex.allCases,
                    selection: Binding(
                        get: { profile.sex },
                        set: {
                            profile.sex = $0
                            try? modelContext.save()
                        }
                    )
                ) { $0.label }

                HStack(spacing: 8) {
                    AlbaStatusBadge(text: profile.activityLevel.label, tone: .optimal)
                    AlbaStatusBadge(text: profile.goal.label, tone: .neutral)
                }
            }
        }
    }

    private var metabolicKPIsCard: some View {
        AlbaCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Metabolismo & Indici")
                    .font(AlbaTypography.cardTitle)
                    .foregroundStyle(AlbaTheme.textPrimary)
                HStack(spacing: 12) {
                    kpiPill(title: "BMI", value: String(format: "%.1f", bmi), detail: HealthCalculator.bmiCategory(bmi: bmi).rawValue)
                    kpiPill(title: "BMR", value: "\(Int(nutritionTargets.bmr))", detail: "kcal basali")
                    kpiPill(title: "TDEE", value: "\(Int(nutritionTargets.tdee))", detail: "Target \(Int(nutritionTargets.targetCalories))")
                }
                let whr = HealthCalculator.waistToHipRatio(waistCm: currentWaist, hipCm: currentHip)
                let whrOk = HealthCalculator.isWaistToHipOptimal(whr, sex: profile.sex)
                HStack {
                    Text("Rapporto Vita / Fianchi (WHR): \(String(format: "%.2f", whr))")
                        .font(AlbaTypography.caption)
                        .foregroundStyle(AlbaTheme.textSecondary)
                    Spacer()
                    AlbaStatusBadge(text: whrOk ? "Armonico" : "Attenzione", tone: whrOk ? .optimal : .warning)
                }
            }
        }
    }

    private func kpiPill(title: String, value: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(AlbaTypography.micro)
                .foregroundStyle(AlbaTheme.textSecondary)
            Text(value)
                .font(AlbaTypography.metric)
                .foregroundStyle(AlbaTheme.textPrimary)
            Text(detail)
                .font(AlbaTypography.micro)
                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                .lineLimit(1)
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                .fill(AlbaTheme.surfaceSecondary.opacity(0.65))
        )
    }

    private var measurementsGridCard: some View {
        AlbaCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Parametri & Target Ideali")
                        .font(AlbaTypography.cardTitle)
                        .foregroundStyle(AlbaTheme.textPrimary)
                    Spacer()
                    Button("Imposta target") { showEditTargets = true }
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    measureTile("Peso", current: currentWeight, target: profile.targetWeightKg, unit: "kg")
                    measureTile("Girovita", current: currentWaist, target: profile.targetWaistCm, unit: "cm")
                    measureTile("Fianchi", current: currentHip, target: profile.targetHipCm, unit: "cm")
                    measureTile("Braccio", current: latest?.armCm ?? 28, target: profile.targetArmCm, unit: "cm")
                    measureTile("Coscia", current: latest?.thighCm ?? 54, target: profile.targetThighCm, unit: "cm")
                    measureTile("Massa grassa", current: currentBodyFat, target: profile.targetBodyFatPercent, unit: "%")
                    measureTile("Massa magra", current: currentLeanMass, target: profile.targetLeanMassPercent, unit: "%")
                }

                AlbaPrimaryButton(title: "Registra nuova rilevazione", icon: "ruler") {
                    showAddMeasurement = true
                }
            }
        }
    }

    private func measureTile(_ title: String, current: Double, target: Double, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(AlbaTypography.micro)
                .foregroundStyle(AlbaTheme.textSecondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(String(format: "%.1f", current))
                    .font(AlbaTypography.metricSmall)
                    .foregroundStyle(AlbaTheme.textPrimary)
                Text(unit)
                    .font(AlbaTypography.micro)
                    .foregroundStyle(AlbaTheme.textSecondary)
            }
            Text("Target: \(String(format: "%.1f", target)) \(unit)")
                .font(AlbaTypography.micro)
                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                .fill(AlbaTheme.surfaceSecondary.opacity(0.55))
        )
    }

    private var chartCard: some View {
        AlbaCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Andamento nel tempo")
                    .font(AlbaTypography.cardTitle)
                    .foregroundStyle(AlbaTheme.textPrimary)
                AlbaSegmentedControl(options: ChartMetric.allCases, selection: $selectedMetric) { $0.rawValue }

                if measurements.isEmpty {
                    Text("Aggiungi almeno una rilevazione per visualizzare il grafico.")
                        .font(AlbaTypography.caption)
                        .foregroundStyle(AlbaTheme.textSecondary)
                } else {
                    let targetValue: Double = {
                        switch selectedMetric {
                        case .weight: return profile.targetWeightKg
                        case .waist: return profile.targetWaistCm
                        case .bodyFat: return profile.targetBodyFatPercent
                        }
                    }()

                    Chart {
                        ForEach(measurements) { m in
                            let val: Double = {
                                switch selectedMetric {
                                case .weight: return m.weightKg
                                case .waist: return m.waistCm
                                case .bodyFat: return m.bodyFatPercent
                                }
                            }()
                            LineMark(
                                x: .value("Data", m.date),
                                y: .value(selectedMetric.rawValue, val)
                            )
                            .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                            .interpolationMethod(.catmullRom)
                            .lineStyle(StrokeStyle(lineWidth: 2.5))

                            PointMark(
                                x: .value("Data", m.date),
                                y: .value(selectedMetric.rawValue, val)
                            )
                            .foregroundStyle(AlbaTheme.accentWarm)
                        }

                        RuleMark(y: .value("Target", targetValue))
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
                            .foregroundStyle(AlbaTheme.accentSecondary)
                            .annotation(position: .top, alignment: .trailing) {
                                Text("Target \(String(format: "%.1f", targetValue))")
                                    .font(AlbaTypography.micro)
                                    .foregroundStyle(AlbaTheme.accentSecondary)
                            }
                    }
                    .chartYScale(domain: .automatic(includesZero: false))
                    .frame(height: 190)
                }
            }
        }
    }
}

private struct AddMeasurementSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var date = Date()
    @State private var weightKg: Double
    @State private var waistCm: Double
    @State private var hipCm: Double
    @State private var armCm: Double
    @State private var thighCm: Double
    @State private var bodyFatPercent: Double
    @State private var notes = ""

    let onSave: (BodyMeasurement) -> Void

    init(
        initialWeight: Double,
        initialWaist: Double,
        initialHip: Double,
        initialArm: Double,
        initialThigh: Double,
        initialBodyFat: Double,
        onSave: @escaping (BodyMeasurement) -> Void
    ) {
        _weightKg = State(initialValue: initialWeight)
        _waistCm = State(initialValue: initialWaist)
        _hipCm = State(initialValue: initialHip)
        _armCm = State(initialValue: initialArm)
        _thighCm = State(initialValue: initialThigh)
        _bodyFatPercent = State(initialValue: initialBodyFat)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Data", selection: $date, displayedComponents: .date)
                Section("Peso & Composizione") {
                    Stepper("Peso: \(String(format: "%.1f", weightKg)) kg", value: $weightKg, in: 35...180, step: 0.2)
                    Stepper("Massa grassa: \(String(format: "%.1f", bodyFatPercent)) %", value: $bodyFatPercent, in: 5...55, step: 0.5)
                    Text("Massa magra stimata: \(String(format: "%.1f", 100 - bodyFatPercent)) %")
                        .foregroundStyle(AlbaTheme.textSecondary)
                }
                Section("Circonferenze (cm)") {
                    Stepper("Vita: \(String(format: "%.1f", waistCm)) cm", value: $waistCm, in: 50...160, step: 0.5)
                    Stepper("Fianchi: \(String(format: "%.1f", hipCm)) cm", value: $hipCm, in: 60...170, step: 0.5)
                    Stepper("Braccio: \(String(format: "%.1f", armCm)) cm", value: $armCm, in: 18...55, step: 0.5)
                    Stepper("Coscia: \(String(format: "%.1f", thighCm)) cm", value: $thighCm, in: 35...90, step: 0.5)
                }
                Section("Note") {
                    TextField("Es. al mattino a digiuno", text: $notes)
                }
            }
            .navigationTitle("Nuova rilevazione")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annulla") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") {
                        let m = BodyMeasurement(
                            date: date,
                            weightKg: weightKg,
                            waistCm: waistCm,
                            hipCm: hipCm,
                            armCm: armCm,
                            thighCm: thighCm,
                            bodyFatPercent: bodyFatPercent,
                            leanMassPercent: max(20, 100 - bodyFatPercent),
                            notes: notes
                        )
                        onSave(m)
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct EditProfileAndTargetsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var profile: UserProfile

    var body: some View {
        NavigationStack {
            Form {
                Section("Dati personali") {
                    TextField("Nome", text: $profile.name)
                    DatePicker("Data di nascita", selection: $profile.birthDate, displayedComponents: .date)
                    Stepper("Altezza: \(Int(profile.heightCm)) cm", value: $profile.heightCm, in: 135...220, step: 1)
                    Picker("Livello attività", selection: Binding(
                        get: { profile.activityLevel },
                        set: { profile.activityLevel = $0 }
                    )) {
                        ForEach(ActivityLevel.allCases) { lvl in
                            Text(lvl.label).tag(lvl)
                        }
                    }
                    Picker("Obiettivo", selection: Binding(
                        get: { profile.goal },
                        set: { profile.goal = $0 }
                    )) {
                        ForEach(WellnessGoal.allCases) { g in
                            Text(g.label).tag(g)
                        }
                    }
                }
                Section("Target Ideali") {
                    Stepper("Peso ideale: \(String(format: "%.1f", profile.targetWeightKg)) kg", value: $profile.targetWeightKg, in: 40...150, step: 0.5)
                    Stepper("Vita ideale: \(String(format: "%.1f", profile.targetWaistCm)) cm", value: $profile.targetWaistCm, in: 55...130, step: 0.5)
                    Stepper("Fianchi ideali: \(String(format: "%.1f", profile.targetHipCm)) cm", value: $profile.targetHipCm, in: 70...140, step: 0.5)
                    Stepper("Braccio ideale: \(String(format: "%.1f", profile.targetArmCm)) cm", value: $profile.targetArmCm, in: 20...50, step: 0.5)
                    Stepper("Coscia ideale: \(String(format: "%.1f", profile.targetThighCm)) cm", value: $profile.targetThighCm, in: 40...80, step: 0.5)
                    Stepper("Massa grassa target: \(String(format: "%.1f", profile.targetBodyFatPercent)) %", value: $profile.targetBodyFatPercent, in: 8...45, step: 0.5)
                    Stepper("Passi giornalieri: \(profile.dailyStepsGoal)", value: $profile.dailyStepsGoal, in: 3000...20000, step: 500)
                }
            }
            .navigationTitle("Profilo & Target")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fine") {
                        profile.targetLeanMassPercent = max(30, 100 - profile.targetBodyFatPercent)
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
        }
    }
}

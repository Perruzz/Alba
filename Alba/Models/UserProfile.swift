import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID = UUID()
    var name: String = "Elena"
    var birthDate: Date = Calendar.current.date(byAdding: .year, value: -31, to: Date()) ?? Date()
    var sexRaw: String = BiologicalSex.donna.rawValue
    var heightCm: Double = 166
    var activityLevelRaw: String = ActivityLevel.moderato.rawValue
    var goalRaw: String = WellnessGoal.ricomposizione.rawValue

    // Target antropometrici personalizzabili
    var targetWeightKg: Double = 60
    var targetWaistCm: Double = 69
    var targetHipCm: Double = 94
    var targetArmCm: Double = 27
    var targetThighCm: Double = 53
    var targetBodyFatPercent: Double = 23
    var targetLeanMassPercent: Double = 77
    var dailyStepsGoal: Int = 8000
    var dailySleepGoalHours: Double = 7.5

    // Preferenze skincare
    var skinTypeRaw: String = SkinType.mista.rawValue
    var workEnvironmentRaw: String = WorkEnvironment.ufficioLuceBlu.rawValue
    var skinConditionsRaw: String = SkinCondition.nessuna.rawValue

    // Impostazioni app & sicurezza
    var appearanceModeRaw: String = AppearanceMode.light.rawValue
    var biometricLockEnabled: Bool = false
    var demoModeEnabled: Bool = false
    var healthKitEnabled: Bool = false
    var notificationsEnabled: Bool = true
    var weeklyReportWeekday: Int = 1 // 1 = Domenica
    var weeklyReportHour: Int = 9
    var weeklyReportMinute: Int = 0
    var aiProviderRaw: String = AIProviderType.local.rawValue
    var hasCompletedOnboarding: Bool = false

    var createdAt: Date = Date()

    init(
        name: String = "Elena",
        birthDate: Date = Calendar.current.date(byAdding: .year, value: -31, to: Date()) ?? Date(),
        sex: BiologicalSex = .donna,
        heightCm: Double = 166,
        activityLevel: ActivityLevel = .moderato,
        goal: WellnessGoal = .ricomposizione
    ) {
        self.name = name
        self.birthDate = birthDate
        self.sexRaw = sex.rawValue
        self.heightCm = heightCm
        self.activityLevelRaw = activityLevel.rawValue
        self.goalRaw = goal.rawValue
    }

    var sex: BiologicalSex {
        get { BiologicalSex(rawValue: sexRaw) ?? .donna }
        set { sexRaw = newValue.rawValue }
    }

    var activityLevel: ActivityLevel {
        get { ActivityLevel(rawValue: activityLevelRaw) ?? .moderato }
        set { activityLevelRaw = newValue.rawValue }
    }

    var goal: WellnessGoal {
        get { WellnessGoal(rawValue: goalRaw) ?? .ricomposizione }
        set { goalRaw = newValue.rawValue }
    }

    var skinType: SkinType {
        get { SkinType(rawValue: skinTypeRaw) ?? .mista }
        set { skinTypeRaw = newValue.rawValue }
    }

    var workEnvironment: WorkEnvironment {
        get { WorkEnvironment(rawValue: workEnvironmentRaw) ?? .ufficioLuceBlu }
        set { workEnvironmentRaw = newValue.rawValue }
    }

    var skinConditions: [SkinCondition] {
        get {
            let items = skinConditionsRaw
                .split(separator: ",")
                .compactMap { SkinCondition(rawValue: String($0)) }
            return items.isEmpty ? [.nessuna] : items
        }
        set {
            let filtered = newValue.filter { $0 != .nessuna }
            skinConditionsRaw = (filtered.isEmpty ? [SkinCondition.nessuna] : filtered)
                .map(\.rawValue)
                .joined(separator: ",")
        }
    }

    var appearanceMode: AppearanceMode {
        get { AppearanceMode(rawValue: appearanceModeRaw) ?? .light }
        set { appearanceModeRaw = newValue.rawValue }
    }

    var aiProvider: AIProviderType {
        get { AIProviderType(rawValue: aiProviderRaw) ?? .local }
        set { aiProviderRaw = newValue.rawValue }
    }

    var ageYears: Int {
        max(14, Calendar.current.dateComponents([.year], from: birthDate, to: Date()).year ?? 30)
    }
}

@Model
final class BodyMeasurement {
    var id: UUID = UUID()
    var date: Date = Date()
    var weightKg: Double = 62.0
    var waistCm: Double = 72.0
    var hipCm: Double = 96.0
    var armCm: Double = 27.5
    var thighCm: Double = 54.5
    var bodyFatPercent: Double = 25.0
    var leanMassPercent: Double = 75.0
    var notes: String = ""

    init(
        date: Date = Date(),
        weightKg: Double,
        waistCm: Double,
        hipCm: Double,
        armCm: Double,
        thighCm: Double,
        bodyFatPercent: Double,
        leanMassPercent: Double,
        notes: String = ""
    ) {
        self.date = date
        self.weightKg = weightKg
        self.waistCm = waistCm
        self.hipCm = hipCm
        self.armCm = armCm
        self.thighCm = thighCm
        self.bodyFatPercent = bodyFatPercent
        self.leanMassPercent = leanMassPercent
        self.notes = notes
    }
}

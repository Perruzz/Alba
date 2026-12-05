import Foundation

struct DailyNutritionTargets: Sendable, Equatable {
    let bmr: Double
    let tdee: Double
    let targetCalories: Double
    let proteinGrams: Double
    let fatGrams: Double
    let carbsGrams: Double
    let fiberGrams: Double
    let veggieServings: Double
}

enum BMICategory: String, Sendable {
    case sottopeso = "Sottopeso"
    case normopeso = "Normopeso"
    case sovrappeso = "Sovrappeso"
    case obesita = "Obesità"
}

enum HealthCalculator {
    static func bmi(weightKg: Double, heightCm: Double) -> Double {
        let heightMeters = max(heightCm / 100.0, 0.5)
        return weightKg / (heightMeters * heightMeters)
    }

    static func bmiCategory(bmi: Double) -> BMICategory {
        switch bmi {
        case ..<18.5: return .sottopeso
        case 18.5..<25.0: return .normopeso
        case 25.0..<30.0: return .sovrappeso
        default: return .obesita
        }
    }

    /// Equazione Mifflin-St Jeor differenziata per sesso biologico.
    static func bmr(sex: BiologicalSex, weightKg: Double, heightCm: Double, ageYears: Int) -> Double {
        let base = (10.0 * weightKg) + (6.25 * heightCm) - (5.0 * Double(ageYears))
        switch sex {
        case .uomo: return max(1100, base + 5.0)
        case .donna: return max(1000, base - 161.0)
        }
    }

    static func tdee(bmr: Double, activityLevel: ActivityLevel) -> Double {
        bmr * activityLevel.multiplier
    }

    static func dailyNutritionTargets(
        sex: BiologicalSex,
        weightKg: Double,
        heightCm: Double,
        ageYears: Int,
        activityLevel: ActivityLevel,
        goal: WellnessGoal
    ) -> DailyNutritionTargets {
        let calculatedBMR = bmr(sex: sex, weightKg: weightKg, heightCm: heightCm, ageYears: ageYears)
        let calculatedTDEE = tdee(bmr: calculatedBMR, activityLevel: activityLevel)
        let floorCalories: Double = sex == .uomo ? 1500 : 1250
        let targetCalories = max(floorCalories, calculatedTDEE + goal.calorieDelta)

        // Ripartizione bilanciata mediterranea-funzionale
        let proteinMultiplier: Double = (goal == .ricomposizione || goal == .massaMagra) ? 1.6 : 1.35
        let proteinGrams = min(max(weightKg * proteinMultiplier, 55), (targetCalories * 0.30) / 4.0)
        let fatGrams = (targetCalories * 0.28) / 9.0
        let remainingCalories = max(120, targetCalories - (proteinGrams * 4.0) - (fatGrams * 9.0))
        let carbsGrams = remainingCalories / 4.0
        let fiberGrams: Double = sex == .uomo ? 34 : 28

        return DailyNutritionTargets(
            bmr: calculatedBMR.rounded(),
            tdee: calculatedTDEE.rounded(),
            targetCalories: targetCalories.rounded(),
            proteinGrams: proteinGrams.rounded(),
            fatGrams: fatGrams.rounded(),
            carbsGrams: carbsGrams.rounded(),
            fiberGrams: fiberGrams,
            veggieServings: 5
        )
    }

    static func waistToHipRatio(waistCm: Double, hipCm: Double) -> Double {
        guard hipCm > 0 else { return 0 }
        return waistCm / hipCm
    }

    static func isWaistToHipOptimal(_ whr: Double, sex: BiologicalSex) -> Bool {
        switch sex {
        case .uomo: return whr <= 0.94
        case .donna: return whr <= 0.84
        }
    }

    static func estimatedDistanceMeters(steps: Int, sex: BiologicalSex) -> Double {
        let strideLength: Double = sex == .uomo ? 0.78 : 0.74
        return Double(max(0, steps)) * strideLength
    }

    static func bloodPressureStatus(systolic: Int, diastolic: Int) -> LabValueStatus {
        if systolic >= 140 || diastolic >= 90 || systolic < 90 || diastolic < 55 {
            return systolic >= 140 || diastolic >= 90 ? .high : .low
        }
        if systolic >= 130 || diastolic >= 85 {
            return .borderlineHigh
        }
        return .optimal
    }

    static func spo2Status(_ spo2: Double) -> LabValueStatus {
        if spo2 < 94 { return .low }
        if spo2 < 96 { return .borderlineLow }
        return .optimal
    }
}

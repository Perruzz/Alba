import Foundation

struct WorkoutRecommendation: Identifiable, Sendable {
    var id: String { routine.id }
    let routine: MicroWorkoutRoutine
    let matchScore: Int
    let reason: String
}

enum WorkoutRecommendationEngine {
    static func recommend(
        sex: BiologicalSex,
        weightKg: Double,
        heightCm: Double,
        bodyFatPercent: Double,
        waistCm: Double,
        hipCm: Double,
        goal: WellnessGoal,
        activityLevel: ActivityLevel
    ) -> [WorkoutRecommendation] {
        let bmi = HealthCalculator.bmi(weightKg: weightKg, heightCm: heightCm)
        let whr = HealthCalculator.waistToHipRatio(waistCm: waistCm, hipCm: hipCm)
        let highBodyFatThreshold: Double = sex == .uomo ? 24.0 : 32.0
        let needsJointFriendly = bmi >= 27.0 || activityLevel == .sedentario
        let needsMetabolicBoost = bmi >= 25.0 || bodyFatPercent > highBodyFatThreshold || !HealthCalculator.isWaistToHipOptimal(whr, sex: sex)

        return WorkoutCatalog.allRoutines.map { routine in
            var score = 60
            var reasons: [String] = []

            switch goal {
            case .ricomposizione, .massaMagra:
                if routine.category == .tonificazioneDolce || routine.category == .pilates {
                    score += 24
                    reasons.append("sostiene massa magra e ricomposizione corporea")
                }
            case .dimagrimentoDolce:
                if routine.category == .cardioDolce || routine.category == .tonificazioneDolce {
                    score += 24
                    reasons.append("stimola il dispendio energetico senza stress articolare")
                }
            case .equilibrio:
                if routine.category == .yoga || routine.category == .pilates {
                    score += 20
                    reasons.append("mantiene armonia tra tono muscolare e flessibilità")
                }
            case .vitalitaEnergia:
                if routine.category == .cardioDolce || routine.category == .mobilita {
                    score += 22
                    reasons.append("riattiva ossigenazione e postura nella giornata")
                }
            }

            if needsJointFriendly && (routine.category == .yoga || routine.category == .mobilita || routine.category == .pilates) {
                score += 12
                reasons.append("a basso impatto sulle articolazioni")
            }

            if needsMetabolicBoost && (routine.category == .tonificazioneDolce || routine.category == .cardioDolce) {
                score += 10
                reasons.append("ottimo per sensibilità metabolica e rapporto vita/fianchi")
            }

            if activityLevel == .sedentario && routine.id == "mobilita_anche_collo" {
                score += 14
                reasons.append("ideale per chi trascorre molte ore seduto")
            }

            let reasonText = reasons.isEmpty
                ? "Sessione compatta da \(routine.formattedDuration) perfetta per mantenere costanza."
                : "Consigliato perché " + reasons.joined(separator: " ed è ") + "."

            return WorkoutRecommendation(
                routine: routine,
                matchScore: min(99, score),
                reason: reasonText
            )
        }
        .sorted { $0.matchScore > $1.matchScore }
    }
}

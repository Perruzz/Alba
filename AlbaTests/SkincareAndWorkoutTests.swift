@testable import Alba
import XCTest

final class SkincareAndWorkoutTests: XCTestCase {
    func testAllMicroWorkoutsDurationAndMandatoryStructure() {
        XCTAssertGreaterThanOrEqual(WorkoutCatalog.allRoutines.count, 6)
        for routine in WorkoutCatalog.allRoutines {
            let total = routine.totalDurationSeconds
            XCTAssertTrue((360...480).contains(total), "Workout \(routine.id) dura \(total)s invece di 360–480s")
            XCTAssertEqual(routine.steps.first?.phase, .riscaldamento, "\(routine.id) deve iniziare col riscaldamento")
            XCTAssertEqual(routine.steps.last?.phase, .defaticamento, "\(routine.id) deve terminare col defaticamento")
            XCTAssertTrue(routine.steps.contains { $0.phase == .esercizio })
            XCTAssertTrue(routine.steps.contains { $0.phase == .pausa })
        }
    }

    func testSkincareRoutinePersonalizationAndProducts() {
        let outdoorRosacea = SkincareEngine.generatePlan(
            skinType: .sensibile,
            environment: .esternoSole,
            conditions: [.rosacea]
        )
        XCTAssertEqual(outdoorRosacea.morningSteps.count, 4)
        XCTAssertEqual(outdoorRosacea.eveningSteps.count, 4)
        XCTAssertTrue(outdoorRosacea.morningSteps.last?.title.contains("SPF 50+") ?? false)
        for step in outdoorRosacea.morningSteps + outdoorRosacea.eveningSteps {
            XCTAssertFalse(step.productExamples.isEmpty)
        }
    }

    func testMealEvaluationFeedback() {
        let targets = HealthCalculator.dailyNutritionTargets(
            sex: .donna,
            weightKg: 60,
            heightCm: 165,
            ageYears: 30,
            activityLevel: .moderato,
            goal: .equilibrio
        )
        let balanced = FoodCatalog.evaluateMeal(
            calories: 480,
            carbs: 48,
            fat: 14,
            protein: 28,
            fiber: 8,
            veggies: 2,
            consumedCaloriesBeforeMeal: 400,
            targets: targets
        )
        XCTAssertEqual(balanced.feedbackLabel, "In equilibrio")

        let lowFiber = FoodCatalog.evaluateMeal(
            calories: 450,
            carbs: 55,
            fat: 12,
            protein: 22,
            fiber: 1.5,
            veggies: 0,
            consumedCaloriesBeforeMeal: 400,
            targets: targets
        )
        XCTAssertEqual(lowFiber.feedbackLabel, "Leggermente carente in fibre")
    }
}

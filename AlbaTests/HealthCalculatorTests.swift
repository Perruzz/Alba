@testable import Alba
import XCTest

final class HealthCalculatorTests: XCTestCase {
    func testBMICalculationAndClassification() {
        let bmi = HealthCalculator.bmi(weightKg: 70, heightCm: 175)
        XCTAssertEqual(bmi, 22.857, accuracy: 0.01)
        XCTAssertEqual(HealthCalculator.bmiCategory(bmi: bmi), .normopeso)
        XCTAssertEqual(HealthCalculator.bmiCategory(bmi: 17.8), .sottopeso)
        XCTAssertEqual(HealthCalculator.bmiCategory(bmi: 26.5), .sovrappeso)
    }

    func testBMRDifferentiatedBySex() {
        let maleBMR = HealthCalculator.bmr(sex: .uomo, weightKg: 70, heightCm: 175, ageYears: 30)
        let femaleBMR = HealthCalculator.bmr(sex: .donna, weightKg: 70, heightCm: 175, ageYears: 30)
        XCTAssertGreaterThan(maleBMR, femaleBMR)
        XCTAssertEqual(maleBMR - femaleBMR, 166.0, accuracy: 0.1)
    }

    func testNutritionTargetsAndFiberDifference() {
        let maleTargets = HealthCalculator.dailyNutritionTargets(
            sex: .uomo,
            weightKg: 78,
            heightCm: 178,
            ageYears: 32,
            activityLevel: .moderato,
            goal: .equilibrio
        )
        let femaleTargets = HealthCalculator.dailyNutritionTargets(
            sex: .donna,
            weightKg: 60,
            heightCm: 165,
            ageYears: 32,
            activityLevel: .moderato,
            goal: .dimagrimentoDolce
        )
        XCTAssertGreaterThan(maleTargets.tdee, maleTargets.bmr)
        XCTAssertEqual(maleTargets.fiberGrams, 34)
        XCTAssertEqual(femaleTargets.fiberGrams, 28)
        XCTAssertLessThan(femaleTargets.targetCalories, femaleTargets.tdee)
    }

    func testWaistToHipRatioThresholds() {
        XCTAssertTrue(HealthCalculator.isWaistToHipOptimal(0.80, sex: .donna))
        XCTAssertFalse(HealthCalculator.isWaistToHipOptimal(0.89, sex: .donna))
        XCTAssertTrue(HealthCalculator.isWaistToHipOptimal(0.89, sex: .uomo))
    }
}

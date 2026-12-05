@testable import Alba
import XCTest

final class WeeklyProtocolEngineTests: XCTestCase {
    func testWeeklyProtocolAggregationAndPDFGeneration() {
        let input = WeeklyInputSnapshot(
            userName: "Elena",
            sex: .donna,
            ageYears: 31,
            heightCm: 166,
            activityLevel: .moderato,
            goal: .ricomposizione,
            dailyStepsGoal: 8000,
            dailySleepGoalHours: 7.5,
            skinType: .mista,
            workEnvironment: .ufficioLuceBlu,
            skinConditions: [.nessuna],
            latestWeightKg: 61.2,
            previousWeightKg: 61.9,
            latestWaistCm: 71.0,
            latestBodyFatPercent: 24.2,
            outOfRangeMarkers: [
                ("Vitamina D (25-OH)", 24.0, "ng/mL", .low, "Esposizione solare e D3", ["Vitamina D3 Solgar"])
            ],
            totalLabMarkersCount: 12,
            latestSystolic: 118,
            latestDiastolic: 74,
            latestSpo2: 98.0,
            averageSteps: 8400,
            averageCalories: 1720,
            averageFiberGrams: 26,
            averageVeggieServings: 4.0,
            mealsLoggedCount: 10,
            workoutsCount: 3,
            workoutMinutes: 21,
            averageSleepHours: 7.6,
            averageRemPercent: 22.0,
            sleepLogsCount: 7,
            meditationMinutes: 18,
            meditationSessions: 3,
            averageMood: 4.0,
            moodEntriesCount: 4,
            skincareCompletedSessions: 6,
            articlesReadCount: 2,
            outfitsLoggedCount: 2,
            treeStageTitle: TreeStage.chiomaRigogliosa.title,
            weeklySapEarned: 260
        )

        let protocolData = WeeklyProtocolEngine.buildProtocol(from: input)
        XCTAssertEqual(protocolData.sections.count, 5)
        XCTAssertTrue((0...100).contains(protocolData.overallBalanceScore))
        XCTAssertFalse(protocolData.headline.isEmpty)

        let pdfData = WeeklyPDFRenderer.renderPDF(protocolData: protocolData)
        XCTAssertGreaterThan(pdfData.count, 1000)
        let header = String(data: pdfData.prefix(5), encoding: .ascii)
        XCTAssertEqual(header, "%PDF-")
    }
}

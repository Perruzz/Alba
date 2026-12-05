@testable import Alba
import XCTest

final class WellnessTreeEngineTests: XCTestCase {
    func testAllSevenStagesProgression() {
        XCTAssertEqual(TreeStage.allCases.count, 7)
        XCTAssertEqual(WellnessTreeEngine.stage(forTotalSap: 0), .seme)
        XCTAssertEqual(WellnessTreeEngine.stage(forTotalSap: 50), .germoglio)
        XCTAssertEqual(WellnessTreeEngine.stage(forTotalSap: 130), .piantina)
        XCTAssertEqual(WellnessTreeEngine.stage(forTotalSap: 250), .giovaneAlbero)
        XCTAssertEqual(WellnessTreeEngine.stage(forTotalSap: 420), .chiomaRigogliosa)
        XCTAssertEqual(WellnessTreeEngine.stage(forTotalSap: 650), .fioritura)
        XCTAssertEqual(WellnessTreeEngine.stage(forTotalSap: 950), .alberoConFrutti)
    }

    func testProgressFractionClampedBetweenZeroAndOne() {
        let (p0, rem0) = WellnessTreeEngine.progressToNextStage(totalSap: 25)
        XCTAssertEqual(p0, 0.5, accuracy: 0.01)
        XCTAssertEqual(rem0, 25)

        let (pMax, remMax) = WellnessTreeEngine.progressToNextStage(totalSap: 1400)
        XCTAssertEqual(pMax, 1.0, accuracy: 0.001)
        XCTAssertEqual(remMax, 0)
    }

    func testNonPunitiveAutumnalRestDetection() {
        let now = Date()
        let oldEvent = (date: now.addingDays(-4), points: 30)
        let restingSnapshot = WellnessTreeEngine.evaluate(events: [oldEvent], referenceDate: now)
        XCTAssertTrue(restingSnapshot.isInAutumnalRest)
        XCTAssertEqual(restingSnapshot.totalSap, 30) // Nessuna perdita di punti!

        let activeSnapshot = WellnessTreeEngine.evaluate(events: [oldEvent, (date: now, points: 20)], referenceDate: now)
        XCTAssertFalse(activeSnapshot.isInAutumnalRest)
    }
}

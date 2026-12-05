@testable import Alba
import XCTest

final class LabReferenceCatalogTests: XCTestCase {
    func testAllNineClinicalCategoriesCovered() {
        XCTAssertEqual(LabCategory.allCases.count, 9)
        for category in LabCategory.allCases {
            let markers = LabReferenceCatalog.markers(in: category)
            XCTAssertFalse(markers.isEmpty, "La categoria \(category.title) non deve essere vuota")
        }
    }

    func testSexDifferentiatedReferenceRanges() {
        // Emoglobina 12.6 g/dL è ottimale per Donna (12.0–15.8), ma bassa per Uomo (13.5–17.5)
        let femaleStatus = LabReferenceCatalog.evaluate(markerKey: "emoglobina", value: 12.6, sex: .donna)
        let maleStatus = LabReferenceCatalog.evaluate(markerKey: "emoglobina", value: 12.6, sex: .uomo)
        XCTAssertEqual(femaleStatus, .optimal)
        XCTAssertEqual(maleStatus, .low)

        // Creatinina 1.15 mg/dL è ottimale per Uomo (0.70–1.25), ma alta per Donna (0.55–1.05)
        XCTAssertEqual(LabReferenceCatalog.evaluate(markerKey: "creatinina", value: 1.15, sex: .uomo), .optimal)
        XCTAssertEqual(LabReferenceCatalog.evaluate(markerKey: "creatinina", value: 1.15, sex: .donna), .high)
    }

    func testEveryMarkerHasPracticalProductExamples() {
        for marker in LabReferenceCatalog.allMarkers {
            XCTAssertFalse(marker.exampleProducts.isEmpty, "Mancano esempi prodotti per \(marker.key)")
        }
    }

    func testItalianOCRParserExtractsCommaAndDotValues() {
        let sampleText = """
        Colesterolo totale 192 mg/dL
        Colesterolo LDL 124 mg/dL
        Glicemia 87 mg/dL
        Emoglobina glicata 5,3 %
        TSH 2,15 mUI/L
        Vitamina D 23 ng/mL
        Creatinina 0,88 mg/dL
        """
        let parsed = LabReportParser.parse(rawText: sampleText)
        XCTAssertEqual(parsed.count, 7)
        let hba1c = parsed.first { $0.markerKey == "hba1c" }
        XCTAssertNotNil(hba1c)
        XCTAssertEqual(hba1c?.value ?? 0, 5.3, accuracy: 0.001)
    }
}

import XCTest
@testable import LubaComponents

@MainActor
final class SelectionSummaryTests: XCTestCase {
    func testBlankFieldsProduceNoControl() {
        for labels in [[], [" ", "\n\t"]] {
            let control = LubaSelectionSummary(labels, clearTitle: "Clear") { XCTFail() }
            XCTAssertNil(control.summary(locale: Locale(identifier: "en_US")))
        }
    }

    func testLocaleDeterminesVisibleAndSpokenConjunction() {
        let control = LubaSelectionSummary([" Notes ", "", "Name\n"], clearTitle: "Clear") { XCTFail() }
        XCTAssertEqual(control.summary(locale: Locale(identifier: "en_US")), "Notes and Name")
        XCTAssertEqual(control.summary(locale: Locale(identifier: "de_DE")), "Notes und Name")
    }

    func testSingleLabelKeepsCallerText() {
        let control = LubaSelectionSummary(["  Größe (m²) "], clearTitle: "Entfernen") { XCTFail() }
        XCTAssertEqual(control.summary(locale: Locale(identifier: "de_DE")), "Größe (m²)")
    }
}

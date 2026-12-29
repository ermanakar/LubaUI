import XCTest

/// Exercise the controls through the accessibility tree. Speech, physical keys,
/// motion preferences and tactile feedback also need hands-on verification.
@MainActor
final class ShowcaseAccessibilityTests: XCTestCase {
    private func launch(_ screen: String, dark: Bool = false, large: Bool = false) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "-showcase-screen", screen, dark ? "-showcase-dark" : "-showcase-light",
            "-AppleLanguages", "(en)", "-AppleLocale", "en_US"
        ]
        if large {
            app.launchArguments += [
                "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"
            ]
        }
        app.launch()
        return app
    }

    private func button(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        let element = app.buttons[identifier]
        XCTAssertTrue(element.waitForExistence(timeout: 10), identifier)
        for _ in 0..<4 where !element.isHittable { app.swipeUp() }
        XCTAssertTrue(element.isHittable, identifier)
        XCTAssertFalse(element.label.isEmpty, identifier)
        XCTAssertGreaterThanOrEqual(element.frame.width, 44, identifier)
        XCTAssertGreaterThanOrEqual(element.frame.height, 44, identifier)
        return element
    }

    #if compiler(>=6.4) && targetEnvironment(simulator)
    @available(iOS 27, *)
    private func voiceOverFocus(through lastLabel: String, role: String = "button") throws -> [String] {
        let service = XCUIDevice.shared.voiceOverService
        let wasEnabled = service.isEnabled
        if !wasEnabled { try service.enable() }
        defer {
            if !wasEnabled { XCTAssertNoThrow(try service.disable()) }
        }

        // Match words rather than punctuation, which varies by system voice.
        var spoken = [String]()
        for _ in 0..<18 {
            let item = try service.moveForward().utterance
            print("VoiceOver output: " + item)
            spoken.append(item.lowercased())
            if item.lowercased().contains(lastLabel) && item.lowercased().contains(role) { break }
        }
        return spoken
    }

    func testVoiceOverSkipsDecorativeFieldElements() throws {
        guard #available(iOS 27, *) else { throw XCTSkip("VoiceOver service requires iOS 27") }
        let app = launch("Text Fields")
        XCTAssertTrue(app.textFields["Email"].waitForExistence(timeout: 10))
        let spoken = try voiceOverFocus(through: "search", role: "field")
        for label in ["email", "password", "search"] {
            XCTAssertTrue(spoken.contains { $0.contains(label) && $0.contains("field") }, label)
            XCTAssertFalse(spoken.contains(label), "Extra label stop for " + label)
        }
        XCTAssertFalse(spoken.contains { $0.contains("image") }, "Decorative icon received focus")
    }

    func testVoiceOverNavigation() throws {
        guard #available(iOS 27, *) else { throw XCTSkip("VoiceOver service requires iOS 27") }
        let app = launch("Pressable")
        let favorite = button("pressable.favorite", in: app)
        favorite.tap()
        XCTAssertTrue(favorite.isSelected)
        let spoken = try voiceOverFocus(through: "option 2")
        let selected = try XCTUnwrap(spoken.firstIndex {
            $0.contains("favorite") && $0.contains("selected") && $0.contains("button")
        })
        let first = try XCTUnwrap(spoken.firstIndex { $0.contains("option 1") && $0.contains("button") })
        let second = try XCTUnwrap(spoken.firstIndex { $0.contains("option 2") && $0.contains("button") })
        XCTAssertLessThan(selected, first)
        XCTAssertLessThan(first, second)
    }

    func testVoiceOverReachesHoldAlternatives() throws {
        guard #available(iOS 27, *) else { throw XCTSkip("VoiceOver service requires iOS 27") }
        let app = launch("Long Pressable")
        XCTAssertTrue(app.buttons["longpress.unlock"].waitForExistence(timeout: 10))
        let spoken = try voiceOverFocus(through: "confirmed deletions")
        for value in ["unlocks 0", "likes 0", "confirmed deletions 0"] {
            XCTAssertEqual(spoken.filter { $0.contains(value) && $0.contains("button") }.count, 1, value)
        }
    }
    #endif

    func testFavoriteAndExclusiveCardSelection() throws {
        let app = launch("Pressable")
        let favorite = button("pressable.favorite", in: app)
        XCTAssertEqual(favorite.label, "Favorite")
        XCTAssertFalse(favorite.isSelected)
        favorite.tap()
        XCTAssertTrue(favorite.isSelected)
        if #available(iOS 17, *) {
            try app.performAccessibilityAudit(for: [
                .contrast, .hitRegion, .sufficientElementDescription, .textClipped
            ])
        }
        let first = button("pressable.option.1", in: app)
        first.tap()
        XCTAssertTrue(first.isSelected)
        let second = button("pressable.option.2", in: app)
        second.tap()
        XCTAssertTrue(second.isSelected)
        XCTAssertFalse(first.isSelected)
    }

    func testCardChoicesExposeSelection() {
        let app = launch("Cards")
        let first = button("cards.option.1", in: app)
        first.tap()
        XCTAssertTrue(first.isSelected)
        let second = button("cards.option.2", in: app)
        second.tap()
        XCTAssertTrue(second.isSelected)
        XCTAssertFalse(first.isSelected)
    }

    func testConfigurationPresetSelection() {
        let app = launch("Configuration", dark: true)
        let standard = button("configuration.preset.default", in: app)
        XCTAssertTrue(standard.isSelected)
        let accessible = button("configuration.preset.accessible", in: app)
        accessible.tap()
        XCTAssertTrue(accessible.isSelected)
        XCTAssertFalse(standard.isSelected)
        XCTAssertGreaterThanOrEqual(standard.frame.height, 48)
    }

    func testEarlyReleaseCancelsAndCompletedHoldUnlocksOnce() {
        let app = launch("Long Pressable")
        let unlock = button("longpress.unlock", in: app)
        // The redundant hold target is deliberately hidden from VoiceOver.
        // Its 64pt icon sits one 16pt gap to the left of the native button.
        let icon = unlock.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5))
            .withOffset(CGVector(dx: -48, dy: 0))
        icon.press(forDuration: 0.3)
        XCTAssertEqual(unlock.value as? String, "Unlocks 0")
        icon.press(forDuration: 2)
        XCTAssertEqual(unlock.value as? String, "Unlocks 1")
    }

    func testLongPressAlternativeRequiresConfirmation() {
        let app = launch("Long Pressable", dark: true)
        let unlock = button("longpress.unlock", in: app)
        XCTAssertEqual(unlock.value as? String, "Unlocks 0")
        unlock.tap()
        XCTAssertEqual(unlock.value as? String, "Unlocks 1")
        let delete = button("longpress.delete", in: app)
        let alert = app.alerts.firstMatch
        delete.tap()
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        alert.buttons["Cancel"].tap()
        XCTAssertEqual(delete.value as? String, "Confirmed deletions 0")
        delete.tap()
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        alert.buttons.matching(identifier: "longpress.confirmDelete").firstMatch.tap()
        XCTAssertEqual(delete.value as? String, "Confirmed deletions 1")
    }

    func testNoticeKeepsDetailsOutOfCollapsedState() {
        let app = launch("Alert", dark: true, large: true)
        let header = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Some files are offline")).firstMatch
        XCTAssertTrue(header.waitForExistence(timeout: 10))
        XCTAssertTrue(header.label.contains("Search covers only the files on this device."))
        let details = app.staticTexts["Connect to the network to include the remaining six files."]
        XCTAssertFalse(details.exists)
        header.tap()
        XCTAssertTrue(details.waitForExistence(timeout: 4))
        XCTAssertEqual(header.value as? String, "Expanded")
        header.tap()
        XCTAssertTrue(details.waitForNonExistence(timeout: 4))
        XCTAssertEqual(header.value as? String, "Collapsed")
    }

    func testCoverageSpeaksUnknownTotalAndMetricUnits() {
        let app = launch("Progress", large: true)
        let fields = app.descendants(matching: .any)
        let coverage = fields["Indexed files"].firstMatch
        XCTAssertTrue(coverage.waitForExistence(timeout: 10))
        XCTAssertEqual(coverage.value as? String, "18 of 24. Six files are still offline.")
        XCTAssertEqual(fields["On disk"].firstMatch.value as? String, "42 megabytes")
        let controls = app.buttons.matching(NSPredicate(format: "label == %@", "Total known"))
        XCTAssertEqual(controls.count, 1)
        let toggle = button("Total known", in: app)
        XCTAssertEqual(toggle.value as? String, "On")
        toggle.tap()
        XCTAssertEqual(toggle.value as? String, "Off")
        XCTAssertEqual(coverage.value as? String, "18, total unknown. Checking the remote library.")
        toggle.tap()
        XCTAssertEqual(coverage.value as? String, "18 of 24. Six files are still offline.")
    }

    func testEmptyResultRecoveryIsReversible() {
        let app = launch("Empty States", dark: true)
        button("Clear Filters", in: app).tap()
        button("Show Favorites", in: app).tap()
        XCTAssertTrue(app.buttons["Clear Filters"].waitForExistence(timeout: 4))
    }

    func testClearingTopicsRemovesTheSummary() {
        let app = launch("Chip")
        let clear = button("Clear selection", in: app)
        XCTAssertEqual(clear.value as? String, "Swift")
        clear.tap()
        XCTAssertTrue(clear.waitForNonExistence(timeout: 4))
    }

    func testExpandableButtonExposesStateAtLargeSizes() {
        let app = launch("Composability", large: true)
        let details = button("composition.details", in: app)
        XCTAssertEqual(details.value as? String, "Collapsed")
        details.tap()
        XCTAssertEqual(details.value as? String, "Expanded")
        details.tap()
        XCTAssertEqual(details.value as? String, "Collapsed")
    }

    func testClearThenRetypeWithoutRefocusing() {
        let app = launch("Settings", dark: true, large: true)
        let project = app.textFields["Project name"]
        XCTAssertTrue(project.waitForExistence(timeout: 10))
        project.tap()
        let clear = button("Clear text", in: app)
        clear.tap()
        XCTAssertFalse(clear.exists)
        XCTAssertTrue(app.staticTexts["Enter a name to save this project."].waitForExistence(timeout: 4))
        project.typeText("Field notes")
        XCTAssertEqual(project.value as? String, "Field notes")
        XCTAssertFalse(app.staticTexts["Enter a name to save this project."].exists)
    }
}

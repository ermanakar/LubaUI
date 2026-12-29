import SwiftUI
import XCTest
#if os(macOS)
import AppKit
#elseif os(iOS)
import UIKit
#endif
import LubaUI
@testable import LubaComponents

final class SummaryComponentTests: XCTestCase {
    @MainActor
    func testCoverageKeepsExactCountsAndFormatsUsingViewLocale() {
        let partial = LubaCoverageIndicator("Files", count: 12_345, total: 15_000)
        XCTAssertEqual(partial.fraction, 12_345.0 / 15_000.0)
        XCTAssertEqual(
            partial.displayValue(locale: Locale(identifier: "de_DE")),
            LubaStrings.coverage("12.345", of: "15.000")
        )
        XCTAssertEqual(
            partial.displayValue(locale: Locale(identifier: "en_US")),
            LubaStrings.coverage("12,345", of: "15,000")
        )
        XCTAssertEqual(LubaCoverageIndicator("Files", count: 0, total: 10).fraction, 0)
        XCTAssertEqual(LubaCoverageIndicator("Files", count: 10, total: 10).fraction, 1)
    }

    @MainActor
    func testEmptyAndUnknownTotalsNeverImplyCompletion() {
        let locale = Locale(identifier: "en_US")
        let empty = LubaCoverageIndicator("Files", count: 0, total: 0)
        XCTAssertNil(empty.fraction)
        XCTAssertEqual(empty.displayValue(locale: locale), LubaStrings.coverage("0", of: "0"))

        let unknown = LubaCoverageIndicator("Files", count: 8, total: nil)
        XCTAssertNil(unknown.fraction)
        XCTAssertEqual(unknown.displayValue(locale: locale), LubaStrings.unknownTotal("8"))
    }

    @MainActor
    func testImpossibleCountsHaveNoBarOrMisleadingValue() {
        let invalid: [(Int, Int?)] = [(-1, nil), (-1, 3), (0, -1), (2, 0), (12, 10)]
        for (count, total) in invalid {
            let item = LubaCoverageIndicator("Files", count: count, total: total)
            XCTAssertNil(item.fraction)
            XCTAssertEqual(item.displayValue(locale: .current), LubaStrings.noData)
        }
    }

    @MainActor
    func testSpokenNoticeKeepsSeverityAndConsequenceWithoutInspectingDetails() {
        let notice = LubaNotice(
            "Offline",
            summary: "Results may be incomplete.",
            style: .warning,
            isExpanded: .constant(false)
        ) {
            Text("Connect to refresh.")
        }
        XCTAssertEqual(notice.spokenSummary, LubaStrings.statusMessage(.warning, "Offline. Results may be incomplete."))
    }

    func testMetricSpeaksProvidedUnitsAndFallsBackToDisplayedValue() {
        let disk = LubaMetricGroup.Metric("Disk", value: "42 MB", accessibilityValue: "42 megabytes")
        XCTAssertEqual(disk.value, "42 MB")
        XCTAssertEqual(disk.accessibilityValue, "42 megabytes")
        XCTAssertEqual(LubaMetricGroup.Metric("Videos", value: "18").accessibilityValue, "18")
    }

    #if os(macOS) || os(iOS)
    @MainActor
    private func height<V: View>(_ view: V, width: CGFloat = 300) -> CGFloat {
        #if os(macOS)
        NSHostingView(rootView: view.frame(width: width)).fittingSize.height
        #else
        UIHostingController(rootView: view)
            .sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude)).height
        #endif
    }

    @MainActor
    func testNoticeFitsTouchTargetAndGrowsOnlyForRevealedDetails() {
        var config = LubaConfig()
        config.minimumTouchTarget = 84
        func sample(_ expanded: Bool) -> some View {
            LubaNotice("Offline", summary: "Try again later.", isExpanded: .constant(expanded)) {
                LubaButton("Retry") {}
            }
            .lubaConfig(config)
        }
        let collapsed = height(sample(false))
        XCTAssertGreaterThanOrEqual(collapsed, config.minimumTouchTarget)
        XCTAssertGreaterThanOrEqual(height(sample(true)) - collapsed, config.minimumTouchTarget)
    }

    @MainActor
    func testRecoveryControlAddsASeparateTouchTarget() {
        var config = LubaConfig()
        config.minimumTouchTarget = 64
        let passive = LubaEmptyState("No matches", message: "Check filters.")
        let actionable = LubaEmptyState("No matches", message: "Check filters.") {
            LubaButton("Reset") {}
        }
        let difference = height(actionable.lubaConfig(config)) - height(passive.lubaConfig(config))
        XCTAssertGreaterThanOrEqual(difference, config.minimumTouchTarget)
    }

    @MainActor
    func testMetricsReflowOnNarrowScreensAndAtAccessibilitySizes() {
        let metrics = LubaMetricGroup([
            .init("Photos", value: "12"),
            .init("Videos", value: "6"),
            .init("Documents", value: "234")
        ])
        let oneRow = height(metrics, width: 500)
        XCTAssertGreaterThan(oneRow, 0)
        XCTAssertGreaterThan(height(metrics, width: 140), oneRow * 2)
        XCTAssertGreaterThan(height(metrics.dynamicTypeSize(.accessibility3), width: 800), oneRow * 2)
        XCTAssertEqual(height(LubaMetricGroup([])), 0)
    }

    @MainActor
    func testCoverageHeadingReflowsWithoutLosingItsValue() {
        let progress = LubaCoverageIndicator("Indexed documents", count: 148, total: 192)
        let wide = height(progress, width: 500)
        let embedded = LubaCoverageIndicator("Indexed documents", count: 148, total: 192, showsTitle: false)
        XCTAssertLessThan(height(embedded, width: 140), height(progress, width: 140))
        XCTAssertEqual(embedded.fraction, progress.fraction)
        XCTAssertGreaterThan(height(progress, width: 140), wide)
        XCTAssertGreaterThan(height(progress.dynamicTypeSize(.accessibility3), width: 800), wide)
    }
    #endif
}

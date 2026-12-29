import SwiftUI
import LubaCore

/// A short group of related values. Switches to a column before any value truncates.
public struct LubaMetricGroup: View {
    @LubaEnvironment private var luba
    @Environment(\.dynamicTypeSize) private var typeSize
    private let metrics: [Metric]

    /// One preformatted measure. Supply a spoken value for units or abbreviations.
    public struct Metric: Equatable, Sendable {
        public let label: String
        public let value: String
        public let accessibilityValue: String

        public init(_ label: String, value: String, accessibilityValue: String? = nil) {
            self.label = label
            self.value = value
            self.accessibilityValue = accessibilityValue ?? value
        }
    }

    /// The order of the metrics also determines their reading order.
    public init(_ metrics: [Metric]) {
        self.metrics = metrics
    }

    public var body: some View {
        if !metrics.isEmpty {
            ViewThatFits(in: .horizontal) {
                if !typeSize.isAccessibilitySize {
                    HStack(alignment: .firstTextBaseline, spacing: luba.spacing.xl) {
                        cells
                    }
                    .fixedSize(horizontal: true, vertical: true)
                }
                VStack(alignment: .leading, spacing: luba.spacing.md) {
                    cells
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var cells: some View {
        ForEach(metrics.indices, id: \.self) { index in
            let metric = metrics[index]
            VStack(alignment: .leading, spacing: luba.spacing.xs) {
                Text(verbatim: metric.value)
                    .font(luba.fonts.title3)
                    .monospacedDigit()
                    .foregroundStyle(luba.colors.textPrimary)
                Text(verbatim: metric.label)
                    .font(luba.fonts.bodySmall)
                    .foregroundStyle(luba.colors.textSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: metric.label))
            .accessibilityValue(Text(verbatim: metric.accessibilityValue))
        }
    }
}

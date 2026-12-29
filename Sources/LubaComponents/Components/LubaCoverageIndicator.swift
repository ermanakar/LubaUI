import SwiftUI
import LubaCore

/// An exact count with a proportional bar when a meaningful total is available.
///
/// Pass a nil total when only the count is known. Invalid ranges display the
/// localized no-data label. A known empty set shows both zeros without a bar.
public struct LubaCoverageIndicator: View {
    @LubaEnvironment private var luba
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize
    private let showsTitle: Bool
    private let title: String
    private let detail: String?
    private let count: Int
    private let total: Int?

    /// Use the optional detail to explain the scope or limitations of the count.
    /// Set `showsTitle` to false if a surrounding tile already displays the title.
    /// The accessibility label always includes it.
    public init(_ title: String, count: Int, total: Int?, detail: String? = nil, showsTitle: Bool = true) {
        self.showsTitle = showsTitle
        self.title = title
        self.count = count
        self.total = total
        self.detail = detail
    }

    var fraction: Double? {
        guard let total, total > 0, (0...total).contains(count) else { return nil }
        return Double(count) / Double(total)
    }

    func displayValue(locale: Locale) -> String {
        guard count >= 0 else { return LubaStrings.noData }
        let number = count.formatted(.number.locale(locale))
        guard let total else { return LubaStrings.unknownTotal(number) }
        guard count <= total else { return LubaStrings.noData }
        return LubaStrings.coverage(number, of: total.formatted(.number.locale(locale)))
    }

    public var body: some View {
        let value = displayValue(locale: locale)
        VStack(alignment: .leading, spacing: luba.spacing.sm) {
            ViewThatFits(in: .horizontal) {
                if !typeSize.isAccessibilitySize {
                    HStack(alignment: .firstTextBaseline, spacing: luba.spacing.md) {
                        heading(value)
                    }
                    .fixedSize(horizontal: true, vertical: true)
                }
                VStack(alignment: .leading, spacing: luba.spacing.xs) {
                    heading(value)
                }
            }
            if let fraction {
                LubaProgressBar(value: fraction)
            }
            if let detail {
                Text(verbatim: detail)
                    .font(luba.fonts.bodySmall)
                    .foregroundStyle(luba.colors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: title))
        .accessibilityValue(Text(verbatim: [value, detail].compactMap { $0 }.joined(separator: ". ")))
    }

    @ViewBuilder
    private func heading(_ value: String) -> some View {
        if showsTitle {
            Text(verbatim: title)
                .font(luba.fonts.headline)
                .foregroundStyle(luba.colors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        Text(verbatim: value)
            .font(luba.fonts.body)
            .monospacedDigit()
            .foregroundStyle(luba.colors.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

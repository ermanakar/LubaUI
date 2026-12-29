import SwiftUI
import LubaCore

/// A compact status summary with an optional reading path for supporting details.
///
/// Keep the consequence and any required action in the title or summary.
/// The header is one disclosure button. Put links and other controls in the details.
public struct LubaNotice<Details: View>: View {
    @LubaEnvironment private var luba
    @Binding private var isExpanded: Bool
    private let title: String
    private let summary: String
    private let style: LubaAlertStyle
    private let details: () -> Details

    /// Supply localized text and a binding owned by the containing screen.
    public init(
        _ title: String,
        summary: String,
        style: LubaAlertStyle = .info,
        isExpanded: Binding<Bool>,
        @ViewBuilder details: @escaping () -> Details
    ) {
        self.title = title
        self.summary = summary
        self.style = style
        self._isExpanded = isExpanded
        self.details = details
    }

    var spokenSummary: String {
        LubaStrings.statusMessage(style.role, [title, summary].joined(separator: ". "))
    }

    public var body: some View {
        LubaExpandableCard(isExpanded: $isExpanded, elevation: .flat) {
            VStack(alignment: .leading, spacing: luba.spacing.xs) {
                HStack(alignment: .firstTextBaseline, spacing: luba.spacing.sm) {
                    Image(systemName: style.icon)
                        .foregroundStyle(style.color(luba.colors))
                        .accessibilityHidden(true)
                    Text(verbatim: title)
                        .foregroundStyle(luba.colors.textPrimary)
                }
                .font(luba.fonts.headline)

                Text(verbatim: summary)
                    .font(luba.fonts.bodySmall)
                    .foregroundStyle(luba.colors.textSecondary)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: spokenSummary))
        } content: {
            VStack(alignment: .leading, spacing: luba.spacing.sm) {
                details()
            }
            .font(luba.fonts.body)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

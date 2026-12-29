import SwiftUI
import LubaCore

/// Shows selected labels next to a single, reversible clear action.
///
/// Pass localized labels, not the contents of personal fields. The parent
/// owns the selection. When no labels remain, the whole control disappears.
///
/// ```swift
/// LubaSelectionSummary(selectedLabels, clearTitle: "Clear selection") {
///     selectedLabels.removeAll()
/// }
/// ```
public struct LubaSelectionSummary: View {
    @LubaEnvironment private var luba
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize
    private let labels: [String]
    private let clearTitle: String
    private let onClear: () -> Void

    public init(_ labels: [String], clearTitle: String, onClear: @escaping () -> Void) {
        self.labels = labels.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        self.clearTitle = clearTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        self.onClear = onClear
    }

    func summary(locale: Locale) -> String? {
        guard !labels.isEmpty else { return nil }
        return labels.formatted(.list(type: .and).locale(locale))
    }

    public var body: some View {
        if let value = summary(locale: locale) {
            ViewThatFits(in: .horizontal) {
                if !typeSize.isAccessibilitySize {
                    HStack(spacing: luba.spacing.md) {
                        contents(value)
                    }
                    .fixedSize(horizontal: true, vertical: true)
                }
                VStack(alignment: .leading, spacing: luba.spacing.xs) {
                    contents(value)
                }
            }
            .padding(.horizontal, luba.spacing.md)
            .padding(.vertical, luba.spacing.xs)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(luba.colors.accentSubtle, in: RoundedRectangle(cornerRadius: luba.radius.md))
        }
    }

    @ViewBuilder
    private func contents(_ value: String) -> some View {
        Text(verbatim: value)
            .font(luba.fonts.bodySmall)
            .foregroundStyle(luba.colors.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityHidden(!clearTitle.isEmpty)
        if !clearTitle.isEmpty {
            Button(action: onClear) {
                Label {
                    Text(verbatim: clearTitle)
                } icon: {
                    Image(systemName: "minus.circle")
                }
                .font(luba.fonts.bodySmall.weight(.semibold))
                .foregroundStyle(luba.colors.accentHover)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minWidth: luba.minimumTouchTarget, minHeight: luba.minimumTouchTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(LubaPressableButtonStyle())
            .accessibilityLabel(Text(verbatim: clearTitle))
            .accessibilityValue(Text(verbatim: value))
        }
    }
}

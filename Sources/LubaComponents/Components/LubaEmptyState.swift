import SwiftUI
import LubaCore

/// A centered explanation for an empty list or search, with optional recovery actions.
/// The parent supplies the surrounding surface, such as a card or a list overlay.
public struct LubaEmptyState<Actions: View>: View {
    @LubaEnvironment private var luba
    private let title: String
    private let message: String
    private let systemImage: String
    private let actions: Actions

    /// Supply localized text, a decorative SF Symbol and any recovery controls.
    public init(
        _ title: String,
        message: String,
        systemImage: String = "tray",
        @ViewBuilder actions: () -> Actions
    ) {
        self.title = title
        self.message = message
        self.systemImage = systemImage
        self.actions = actions()
    }

    public var body: some View {
        VStack(spacing: luba.spacing.lg) {
            LubaCircledIcon(systemImage, size: .xl, style: .subtle)
                .accessibilityHidden(true)

            VStack(spacing: luba.spacing.xs) {
                Text(verbatim: title)
                    .font(luba.fonts.headline)
                    .foregroundStyle(luba.colors.textPrimary)
                Text(verbatim: message)
                    .font(luba.fonts.body)
                    .foregroundStyle(luba.colors.textSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)

            actions
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, luba.spacing.lg)
    }
}

public extension LubaEmptyState where Actions == EmptyView {
    /// An informational state without a recovery action.
    init(_ title: String, message: String, systemImage: String = "tray") {
        self.init(title, message: message, systemImage: systemImage) {
            EmptyView()
        }
    }
}

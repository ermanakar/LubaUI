//
//  LubaPressable.swift
//  LubaUI
//
//  Reusable press interaction primitive.
//  The DNA of tappable elements — extract once, use everywhere.
//
//  Usage:
//  ```swift
//  Button("Favorite") { toggleFavorite() }
//      .buttonStyle(LubaPressableButtonStyle())
//  ```
//

import SwiftUI

// MARK: - Haptic Style

/// Semantic haptic feedback styles.
/// Maps intent to physical sensation.
public enum LubaHapticStyle: Sendable {
    /// Subtle tap — buttons, toggles
    case light

    /// Confident tap — primary actions
    case medium

    /// Emphatic tap — destructive or important actions
    case heavy

    /// Gentle tap — passive interactions
    case soft

    /// Tick — selection changes, pickers
    case selection

    /// Celebration — task complete, success
    case success

    /// Caution — validation issues
    case warning

    /// Alert — errors, failures
    case error

    func trigger(intensity: CGFloat? = nil) {
        switch self {
        case .light: LubaHaptics.light(intensity: intensity)
        case .medium: LubaHaptics.medium(intensity: intensity)
        case .heavy: LubaHaptics.heavy(intensity: intensity)
        case .soft: LubaHaptics.soft(intensity: intensity)
        case .selection: LubaHaptics.selection()
        case .success: LubaHaptics.success()
        case .warning: LubaHaptics.warning()
        case .error: LubaHaptics.error()
        }
    }
}

// MARK: - Pressable Modifier

/// Makes any view respond to press with scale, animation, and haptics.
public struct LubaPressableModifier: ViewModifier {
    let scale: CGFloat
    let animation: Animation
    let haptic: LubaHapticStyle?
    let action: () -> Void

    @State private var isPressed = false
    @LubaEnvironment private var luba

    public init(
        scale: CGFloat = LubaMotion.pressScale,
        animation: Animation = LubaMotion.pressAnimation,
        haptic: LubaHapticStyle? = .light,
        action: @escaping () -> Void
    ) {
        self.scale = scale
        self.animation = animation
        self.haptic = haptic
        self.action = action
    }

    public func body(content: Content) -> some View {
        #if os(tvOS)
        Button(action: triggerAction) { content }
            .buttonStyle(LubaPressableButtonStyle(scale: scale, animation: animation))
        #else
        content
            .scaleEffect(luba.motion.pressScale(isPressed ? scale : 1.0))
            .animation(luba.motion.decorative(animation), value: isPressed)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let distance = hypot(value.translation.width, value.translation.height)
                        if distance > LubaMotion.tapMovementTolerance {
                            isPressed = false
                        } else if !isPressed {
                            isPressed = true
                        }
                    }
                    .onEnded { _ in
                        let wasPressed = isPressed
                        isPressed = false
                        if wasPressed {
                            triggerAction()
                        }
                    }
            )
        #endif
    }

    private func triggerAction() {
        if luba.hapticsEnabled, let haptic = haptic {
            luba.haptics.trigger(haptic)
        }
        action()
    }
}

// MARK: - View Extension

public extension View {
    /// Make any view pressable with the Luba feel.
    ///
    /// This gesture alone provides no keyboard or VoiceOver activation.
    /// For an action, prefer a native Button with LubaPressableButtonStyle.
    ///
    /// - Parameters:
    ///   - scale: How much the view shrinks on press (default: 0.97)
    ///   - animation: The press animation (default: quick spring)
    ///   - haptic: Haptic feedback style, or nil for none
    ///   - action: The action to perform on tap
    func lubaPressable(
        scale: CGFloat = LubaMotion.pressScale,
        animation: Animation = LubaMotion.pressAnimation,
        haptic: LubaHapticStyle? = .light,
        action: @escaping () -> Void
    ) -> some View {
        modifier(LubaPressableModifier(
            scale: scale,
            animation: animation,
            haptic: haptic,
            action: action
        ))
    }
}

// MARK: - Button Styles

/// A ButtonStyle that applies Luba's press scale animation.
/// Use when you need SwiftUI Button's accessibility features.
public struct LubaPressableButtonStyle: ButtonStyle {
    let scale: CGFloat
    let animation: Animation

    @LubaEnvironment private var luba

    public init(
        scale: CGFloat = LubaMotion.pressScale,
        animation: Animation = LubaMotion.pressAnimation
    ) {
        self.scale = scale
        self.animation = animation
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(luba.motion.pressScale(configuration.isPressed ? scale : 1.0))
            .animation(luba.motion.decorative(animation), value: configuration.isPressed)
    }
}

/// A ButtonStyle that exposes press state for components that need it.
/// Used by LubaButton to change colors on press.
public struct LubaInteractiveButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool
    let scale: CGFloat
    let animation: Animation

    @LubaEnvironment private var luba

    public init(
        isPressed: Binding<Bool>,
        scale: CGFloat = LubaMotion.pressScale,
        animation: Animation = LubaMotion.pressAnimation
    ) {
        self._isPressed = isPressed
        self.scale = scale
        self.animation = animation
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(luba.motion.pressScale(configuration.isPressed ? scale : 1.0))
            .animation(luba.motion.decorative(animation), value: configuration.isPressed)
            .preference(key: PressStateKey.self, value: configuration.isPressed)
            .onPreferenceChange(PressStateKey.self) { value in
                isPressed = value
            }
    }
}

// PreferenceKey for propagating press state (iOS 16 compatible)
private struct PressStateKey: PreferenceKey {
    static let defaultValue: Bool = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = nextValue()
    }
}

// MARK: - Preview

#Preview("Pressable Modifier") {
    struct PreviewWrapper: View {
        @State private var count = 0

        var body: some View {
            VStack(spacing: LubaSpacing.lg) {
                Text("Favorites: \(count)")
                    .font(LubaTypography.headline)
                HStack(spacing: LubaSpacing.lg) {
                    Image(systemName: "heart.fill")
                        .font(LubaTypography.title)
                        .foregroundStyle(LubaColors.accent)
                        .padding(LubaSpacing.md)
                        .contentShape(Rectangle())
                        .lubaPressable(haptic: .medium) { count += 1 }
                        .accessibilityHidden(true)
                    Button("Add favorite") { count += 1 }
                        .buttonStyle(LubaPressableButtonStyle())
                }
            }
            .padding(LubaSpacing.lg)
            .background(LubaColors.background)
        }
    }

    return PreviewWrapper()
}

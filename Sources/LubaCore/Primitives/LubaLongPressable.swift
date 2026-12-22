//
//  LubaLongPressable.swift
//  LubaUI
//
//  Reusable long press interaction primitive.
//  Long press with visual progress feedback and haptics.
//
//  Usage:
//  ```swift
//  HStack {
//      Image(systemName: "archivebox")
//          .accessibilityHidden(true)
//          .lubaLongPressable(showProgress: true) { archive() }
//      Button("Archive") { archive() }
//  }
//  ```
//

import SwiftUI

// MARK: - Long Press Tokens

/// Configuration for long press interaction.
public enum LubaLongPressTokens {
    /// Default duration to complete the long press
    public static let defaultDuration: Double = 0.8

    /// Minimum duration (can't be faster than this)
    public static let minimumDuration: Double = 0.3

    /// Scale effect while pressing
    public static let pressScale: CGFloat = 0.95

    /// Progress ring stroke width ratio (relative to size)
    public static let progressStrokeRatio: CGFloat = 0.08

    /// Default progress ring size
    public static let defaultProgressSize: CGFloat = 48

    /// Progress ring color
    public static var progressColor: Color { LubaThemeColors.default.accent }

    /// Progress ring background color
    public static var progressBackgroundColor: Color { LubaThemeColors.default.fill }
}

// tvOS uses the remote's Select button and has no pointer travel distance.
private extension View {
    @ViewBuilder
    func lubaHold(duration: Double, perform: @escaping () -> Void,
                  pressing: @escaping (Bool) -> Void) -> some View {
        #if os(tvOS)
        focusable()
            .onLongPressGesture(minimumDuration: duration, perform: perform, onPressingChanged: pressing)
        #else
        onLongPressGesture(minimumDuration: duration, maximumDistance: 50,
                           perform: perform, onPressingChanged: pressing)
        #endif
    }
}

// MARK: - Long Pressable Modifier

/// Makes any view respond to long press with optional visual progress.
public struct LubaLongPressableModifier: ViewModifier {
    let duration: Double
    let showProgress: Bool
    let progressSize: CGFloat
    let hapticOnStart: LubaHapticStyle?
    let hapticOnComplete: LubaHapticStyle
    let action: () -> Void

    @State private var isPressed = false
    @State private var progress: CGFloat = 0
    @LubaEnvironment private var luba

    public init(
        duration: Double = LubaLongPressTokens.defaultDuration,
        showProgress: Bool = false,
        progressSize: CGFloat = LubaLongPressTokens.defaultProgressSize,
        hapticOnStart: LubaHapticStyle? = .light,
        hapticOnComplete: LubaHapticStyle = .success,
        action: @escaping () -> Void
    ) {
        self.duration = max(LubaLongPressTokens.minimumDuration, duration)
        self.showProgress = showProgress
        self.progressSize = progressSize
        self.hapticOnStart = hapticOnStart
        self.hapticOnComplete = hapticOnComplete
        self.action = action
    }

    public func body(content: Content) -> some View {
        content
            .scaleEffect(luba.motion.pressScale(isPressed ? LubaLongPressTokens.pressScale : 1.0))
            .animation(luba.motion.decorative(LubaMotion.pressAnimation), value: isPressed)
            .overlay(
                Group {
                    if showProgress {
                        progressRing
                            .opacity(isPressed ? 1 : 0)
                            .animation(luba.motion.animation(.easeOut(duration: 0.15)), value: isPressed)
                    }
                }
            )
            .lubaHold(duration: duration, perform: completePress) { pressing in
                if pressing { startPress() } else { cancelPress() }
            }
    }

    private var progressRing: some View {
        ZStack {
            // Background ring
            Circle()
                .strokeBorder(
                    luba.colors.fill,
                    lineWidth: progressSize * LubaLongPressTokens.progressStrokeRatio
                )

            // Progress ring
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    luba.colors.accent,
                    style: StrokeStyle(
                        lineWidth: progressSize * LubaLongPressTokens.progressStrokeRatio,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
        }
        .frame(width: progressSize, height: progressSize)
    }

    private func startPress() {
        isPressed = true
        progress = 0

        // Start haptic
        if luba.hapticsEnabled, let haptic = hapticOnStart {
            luba.haptics.trigger(haptic)
        }

        // Animate progress smoothly
        // The ring's fill *is* the countdown, so it survives Reduce Motion.
        if let fill = luba.motion.continuous(.linear(duration: duration)) {
            withAnimation(fill) { progress = 1.0 }
        } else {
            progress = 1.0
        }
    }

    private func cancelPress() {
        isPressed = false
        luba.motion.run(.easeOut(duration: 0.15)) {
            progress = 0
        }
    }

    private func completePress() {
        // Completion haptic
        if luba.hapticsEnabled {
            luba.haptics.trigger(hapticOnComplete)
        }

        // Trigger action
        action()
        
        // Reset state instantly upon completion
        isPressed = false
        luba.motion.run(.easeOut(duration: 0.15)) {
            progress = 0
        }
    }
}

// MARK: - View Extension

public extension View {
    /// Make any view respond to long press.
    ///
    /// Offer a visible native Button for people who cannot perform a hold.
    /// Route both paths through the same confirmation for destructive actions.
    ///
    /// - Parameters:
    ///   - duration: How long to hold (default: 0.8s)
    ///   - showProgress: Whether to show a circular progress indicator
    ///   - progressSize: Size of the progress ring
    ///   - hapticOnStart: Haptic when press begins
    ///   - hapticOnComplete: Haptic when action triggers
    ///   - action: The action to perform on completion
    func lubaLongPressable(
        duration: Double = LubaLongPressTokens.defaultDuration,
        showProgress: Bool = false,
        progressSize: CGFloat = LubaLongPressTokens.defaultProgressSize,
        hapticOnStart: LubaHapticStyle? = .light,
        hapticOnComplete: LubaHapticStyle = .success,
        action: @escaping () -> Void
    ) -> some View {
        modifier(LubaLongPressableModifier(
            duration: duration,
            showProgress: showProgress,
            progressSize: progressSize,
            hapticOnStart: hapticOnStart,
            hapticOnComplete: hapticOnComplete,
            action: action
        ))
    }
}

// MARK: - Standalone Progress View

/// A hold gesture with built-in progress visualization.
/// Provide an equivalent native Button alongside the hold target. Both
/// controls should request confirmation before any destructive action.
public struct LubaLongPressButton: View {
    @LubaEnvironment private var luba
    let icon: String
    let label: String?
    let duration: Double
    let size: CGFloat
    private let customColor: Color?
    private var color: Color { customColor ?? luba.colors.accent }
    let action: () -> Void

    @State private var isPressed = false
    @State private var progress: CGFloat = 0

    public init(
        icon: String,
        label: String? = nil,
        duration: Double = LubaLongPressTokens.defaultDuration,
        size: CGFloat = 56,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.label = label
        self.duration = max(LubaLongPressTokens.minimumDuration, duration)
        self.size = size
        self.customColor = nil
        self.action = action
    }

    public init(
        icon: String,
        label: String? = nil,
        duration: Double = LubaLongPressTokens.defaultDuration,
        size: CGFloat = 56,
        color: Color = LubaLongPressTokens.progressColor,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.label = label
        self.duration = max(LubaLongPressTokens.minimumDuration, duration)
        self.size = size
        self.customColor = color
        self.action = action
    }

    public var body: some View {
        VStack(spacing: 8) {
            ZStack {
                // Background
                Circle()
                    .fill(isPressed ? color.opacity(0.15) : luba.colors.surfaceHover)
                    .frame(width: size, height: size)

                // Progress ring
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        color,
                        style: StrokeStyle(
                            lineWidth: size * 0.06,
                            lineCap: .round
                        )
                    )
                    .frame(width: size - 8, height: size - 8)
                    .rotationEffect(.degrees(-90))
                    .opacity(isPressed ? 1 : 0)
                    .animation(luba.motion.animation(.easeOut(duration: 0.15)), value: isPressed)

                // Icon
                Image(systemName: icon)
                    .font(.system(size: size * 0.35))
                    .foregroundStyle(isPressed ? color : luba.colors.textSecondary)
            }
            .scaleEffect(luba.motion.pressScale(isPressed ? 0.95 : 1.0))
            .animation(luba.motion.decorative(LubaMotion.pressAnimation), value: isPressed)
            .lubaHold(duration: duration, perform: completePress) { pressing in
                if pressing { startPress() } else { cancelPress() }
            }

            if let label = label {
                Text(label)
                    .font(luba.fonts.caption)
                    .foregroundStyle(luba.colors.textSecondary)
            }
        }
    }

    private func startPress() {
        isPressed = true
        progress = 0

        if luba.hapticsEnabled {
            luba.haptics.trigger(.light)
        }

        // The ring's fill *is* the countdown, so it survives Reduce Motion.
        if let fill = luba.motion.continuous(.linear(duration: duration)) {
            withAnimation(fill) { progress = 1.0 }
        } else {
            progress = 1.0
        }
    }

    private func cancelPress() {
        isPressed = false
        luba.motion.run(.easeOut(duration: 0.15)) {
            progress = 0
        }
    }

    private func completePress() {
        if luba.hapticsEnabled {
            luba.haptics.trigger(.success)
        }

        action()
        
        isPressed = false
        luba.motion.run(.easeOut(duration: 0.15)) {
            progress = 0
        }
    }
}

// MARK: - Preview

#Preview("Long Pressable") {
    struct PreviewWrapper: View {
        @State private var unlocks = 0
        @State private var likes = 0

        var body: some View {
            VStack(spacing: LubaSpacing.xl) {
                HStack(spacing: LubaSpacing.lg) {
                    Image(systemName: "lock.fill")
                        .font(LubaTypography.title)
                        .padding(LubaSpacing.lg)
                        .contentShape(Rectangle())
                        .lubaLongPressable(duration: 1.5, showProgress: true) { unlocks += 1 }
                        .accessibilityHidden(true)
                    Button("Unlock") { unlocks += 1 }
                        .accessibilityValue(Text("Unlocks: \(unlocks)"))
                }
                Text("Unlocks: \(unlocks)")

                HStack(spacing: LubaSpacing.lg) {
                    LubaLongPressButton(icon: "heart.fill", duration: 0.5) { likes += 1 }
                        .accessibilityHidden(true)
                    Button("Like") { likes += 1 }
                        .accessibilityValue(Text("Likes: \(likes)"))
                }
                Text("Likes: \(likes)")
            }
            .padding(LubaSpacing.lg)
            .background(LubaColors.background)
        }
    }

    return PreviewWrapper()
}

//
//  LubaAccessibility.swift
//  LubaUI
//
//  Accessibility utilities and enforcement.
//

import SwiftUI

// MARK: - Accessibility Label Protocol

/// Protocol for components that require accessibility labels.
public protocol LubaAccessible {
    /// The accessibility label for this component
    var accessibilityLabel: String { get }
    
    /// The accessibility hint (optional)
    var accessibilityHint: String? { get }
}

public extension LubaAccessible {
    var accessibilityHint: String? { nil }
}

// MARK: - Accessibility Modifiers

public extension View {
    /// Apply standard LubaUI accessibility configuration.
    func lubaAccessible(
        label: String,
        hint: String? = nil,
        traits: AccessibilityTraits = []
    ) -> some View {
        self
            .accessibilityLabel(label)
            .accessibilityHint(hint ?? "")
            .accessibilityAddTraits(traits)
    }
    
    /// Mark as a button for accessibility.
    func lubaAccessibleButton(_ label: String, hint: String? = nil) -> some View {
        lubaAccessible(label: label, hint: hint, traits: .isButton)
    }
    
    /// Mark as a header for accessibility.
    func lubaAccessibleHeader(_ label: String) -> some View {
        lubaAccessible(label: label, traits: .isHeader)
    }
    
    /// Ensure minimum touch target size, using the global configuration.
    ///
    /// - Note: Inside a LubaUI component, prefer `lubaMinTouchTarget(luba)` so
    ///   the subtree's `.lubaConfig(…)` is honored.
    func lubaMinTouchTarget() -> some View {
        self.frame(
            minWidth: LubaConfig.shared.minimumTouchTarget,
            minHeight: LubaConfig.shared.minimumTouchTarget
        )
    }
}

// MARK: - Reduced Motion

/// Utilities for respecting the user's reduced motion preference.
///
/// - Important: These only see `LubaConfig.shared.animationsEnabled` — they are
///   blind to the system Reduce Motion setting and to subtree configuration.
///   Use ``LubaMotionPolicy`` (via `@LubaEnvironment`) in views instead.
public enum LubaReducedMotion {
    /// Returns the animation if animations are enabled in `LubaConfig.shared`, otherwise nil.
    @available(*, deprecated, message: "Use LubaMotionPolicy via @LubaEnvironment; it also honors system Reduce Motion.")
    public static func animation(_ animation: Animation) -> Animation? {
        LubaConfig.shared.animationsEnabled ? animation : nil
    }

    /// A safe, minimal animation that respects config settings.
    @available(*, deprecated, message: "Use LubaMotionPolicy via @LubaEnvironment; it also honors system Reduce Motion.")
    public static var safe: Animation? {
        LubaConfig.shared.animationsEnabled ? .easeOut(duration: 0.2) : nil
    }
}

// MARK: - Accessibility Announcements

/// Helpers for posting VoiceOver accessibility notifications.
public struct LubaAnnounce {
    /// Announce a message to VoiceOver users.
    public static func message(_ text: String) {
        #if os(iOS)
        LubaHaptics.onMain { UIAccessibility.post(notification: .announcement, argument: text) }
        #endif
    }
    
    /// Notify VoiceOver of a screen change, optionally announcing text.
    public static func screenChanged(_ text: String? = nil) {
        #if os(iOS)
        LubaHaptics.onMain { UIAccessibility.post(notification: .screenChanged, argument: text) }
        #endif
    }
    
    /// Notify VoiceOver of a layout change, optionally focusing an element.
    /// Pass UIKit focus targets from the main actor.
    #if os(iOS)
    @MainActor
    #endif
    public static func layoutChanged(_ element: Any? = nil) {
        #if os(iOS)
        UIAccessibility.post(notification: .layoutChanged, argument: element)
        #endif
    }
}

// MARK: - Focus Management

public extension View {
    /// Mark this element for accessibility focus.
    /// Note: Focus management should be handled by the system in most cases.
    @ViewBuilder
    func lubaAccessibilityFocusable() -> some View {
        self.accessibilityElement(children: .contain)
    }
}

// MARK: - Contrast Checker

/// WCAG 2.1 contrast ratio checking.
///
/// Usage:
/// ```swift
/// let ratio = LubaContrast.contrastRatio(foreground: .white, background: .black) // 21.0
/// let passes = LubaContrast.meetsAA(foreground: luba.colors.textPrimary, background: luba.colors.background)
/// ```
public enum LubaContrast {
    /// Calculate contrast in the current appearance. Translucent backgrounds
    /// are composed over white. Pass a canvas for other underlying surfaces.
    public static func contrastRatio(foreground: Color, background: Color) -> Double {
        contrastRatio(foreground: foreground, background: background, canvas: .white)
    }

    /// Compose the background over an opaque canvas, then the foreground over
    /// that result. An unresolved color or non-opaque canvas fails closed.
    public static func contrastRatio(
        foreground: Color, background: Color, canvas: Color, scheme: ColorScheme? = nil
    ) -> Double {
        guard let fg = LubaSRGB(foreground, scheme: scheme),
              let bg = LubaSRGB(background, scheme: scheme),
              let base = LubaSRGB(canvas, scheme: scheme), base.alpha == 1 else { return 1 }
        let composite = bg.over(base)
        return LubaSRGB.ratio(fg.over(composite).luminance, composite.luminance)
    }

    /// Return whichever of black and white has higher contrast for each appearance.
    public static func foreground(on background: Color, canvas: Color = LubaColors.surface) -> Color {
        func pick(_ scheme: ColorScheme) -> Color {
            let black = contrastRatio(foreground: .black, background: background, canvas: canvas, scheme: scheme)
            let white = contrastRatio(foreground: .white, background: background, canvas: canvas, scheme: scheme)
            return black > white ? .black : .white
        }
        return LubaColors.adaptive(light: pick(.light), dark: pick(.dark))
    }

    /// Pressed fills move away from the label without leaking the parent surface.
    static func pressed(_ background: Color, foreground: Color, canvas: Color) -> Color {
        func shade(_ scheme: ColorScheme) -> Color {
            guard let fg = LubaSRGB(foreground, scheme: scheme),
                  let fill = LubaSRGB(background, scheme: scheme),
                  let base = LubaSRGB(canvas, scheme: scheme), base.alpha == 1 else { return background }
            let bg = fill.over(base)
            let ink = fg.luminance > bg.luminance ? Color.black : Color.white
            guard let tint = LubaSRGB(ink.opacity(0.12), scheme: scheme) else { return background }
            return Color(hex: tint.over(bg).hex)
        }
        return LubaColors.adaptive(light: shade(.light), dark: shade(.dark))
    }

    /// Check if two colors meet WCAG AA contrast ratio (4.5:1 for normal text, 3:1 for large text).
    public static func meetsAA(foreground: Color, background: Color, largeText: Bool = false) -> Bool {
        contrastRatio(foreground: foreground, background: background) >= (largeText ? 3.0 : 4.5)
    }

    /// Check if two colors meet WCAG AAA contrast ratio (7:1 for normal text, 4.5:1 for large text).
    public static func meetsAAA(foreground: Color, background: Color, largeText: Bool = false) -> Bool {
        contrastRatio(foreground: foreground, background: background) >= (largeText ? 4.5 : 7.0)
    }
}

// MARK: - A11y Debug View

/// Debug overlay showing accessibility information
public struct LubaA11yDebugView: View {
    let label: String
    let traits: [String]
    
    public init(label: String, traits: [String] = []) {
        self.label = label
        self.traits = traits
    }
    
    public var body: some View {
        if LubaConfig.shared.showDebugOutlines {
            VStack(alignment: .leading, spacing: 2) {
                Text("A11y: \(label)")
                    .font(.system(size: 8, design: .monospaced))
                
                if !traits.isEmpty {
                    Text(traits.joined(separator: ", "))
                        .font(.system(size: 7, design: .monospaced))
                }
            }
            .padding(2)
            .background(Color.purple.opacity(0.3))
            .foregroundStyle(.purple)
        }
    }
}

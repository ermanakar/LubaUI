//
//  LubaToggle.swift
//  LubaUI
//
//  A refined toggle switch with haptic feedback.
//
//  Architecture:
//  - Uses LubaToggleTokens for sizing
//  - Uses LubaMotion for animations
//  - Reads LubaConfig for haptics
//

import SwiftUI
import LubaCore

// MARK: - LubaToggle

/// A refined toggle switch with optional label.
///
/// Usage:
/// ```swift
/// LubaToggle(isOn: $darkMode, label: "Dark Mode")
/// ```
public struct LubaToggle: View {
    @LubaEnvironment private var luba
    @Binding private var isOn: Bool
    private let label: String?
    private let isDisabled: Bool


    /// Creates a toggle switch.
    ///
    /// - Parameters:
    ///   - isOn: Binding to the on/off state.
    ///   - label: Optional text displayed to the left of the switch.
    ///   - isDisabled: When `true`, the toggle is non-interactive.
    public init(
        isOn: Binding<Bool>,
        label: String? = nil,
        isDisabled: Bool = false
    ) {
        self._isOn = isOn
        self.label = label
        self.isDisabled = isDisabled
    }

    public var body: some View {
        Button(action: toggle) {
            HStack(spacing: LubaToggleTokens.labelSpacing) {
                labelView
                toggleTrack
            }
            .frame(minHeight: LubaToggleTokens.minTouchTarget)
            .lubaMinTouchTarget(luba)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .opacity(isDisabled ? LubaMotion.disabledOpacity : 1)
        .animation(luba.motion.animation(LubaMotion.micro), value: isOn)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label ?? LubaStrings.toggle)
        .accessibilityValue(isOn ? LubaStrings.on : LubaStrings.off)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Subviews

    @ViewBuilder
    private var labelView: some View {
        if let label = label {
            Text(label)
                .font(luba.fonts.bodySmall)
                .foregroundStyle(luba.colors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
    }

    private var toggleTrack: some View {
        ZStack(alignment: isOn ? .trailing : .leading) {
            // Track
            Capsule()
                .fill(isOn ? luba.colors.accent : luba.colors.fill)
                .frame(width: LubaToggleTokens.trackWidth, height: LubaToggleTokens.trackHeight)

            // Thumb
            Circle()
                .fill(isOn ? luba.colors.textOnAccent : luba.colors.textSecondary)
                .frame(width: LubaToggleTokens.thumbSize, height: LubaToggleTokens.thumbSize)
                .shadow(
                    color: Color.black.opacity(LubaToggleTokens.thumbShadowOpacity),
                    radius: LubaToggleTokens.thumbShadowRadius,
                    y: 1
                )
                .padding(.horizontal, LubaToggleTokens.thumbPadding)
        }
    }

    // MARK: - Actions

    private func toggle() {
        if luba.hapticsEnabled {
            luba.haptics.trigger(.light)
        }
        isOn.toggle()
    }
}

// MARK: - Preview

#Preview("Toggle") {
    VStack(spacing: 0) {
        LubaToggle(isOn: .constant(false), label: "Dark Mode")
        LubaToggle(isOn: .constant(true), label: "Notifications")
        LubaToggle(isOn: .constant(false), label: "Auto-save")
        LubaToggle(isOn: .constant(true), label: "Disabled", isDisabled: true)
    }
    .padding(20)
    .background(LubaColors.background)
}

//
//  LubaSlider.swift
//  LubaUI
//
//  A refined slider with haptic feedback at bounds.
//
//  Architecture:
//  - Uses LubaSliderTokens for sizing
//  - Uses LubaMotion for animations
//  - Reads LubaConfig for haptics
//

import SwiftUI
import LubaCore

// MARK: - LubaSlider

/// A refined slider with optional label and value display.
///
/// Usage:
/// ```swift
/// LubaSlider(value: $volume, in: 0...100, label: "Volume", showValue: true)
/// ```
public struct LubaSlider: View {
    @LubaEnvironment private var luba
    @Binding private var value: Double
    private let range: ClosedRange<Double>
    private let step: Double?
    private let label: String?
    private let showValue: Bool
    private let isDisabled: Bool

    @State private var lastHapticValue: Double = 0
    @State private var isDragging = false


    /// Creates a slider.
    ///
    /// - Parameters:
    ///   - value: Binding to the current value.
    ///   - range: The allowable range of values.
    ///   - step: Optional step increment; `nil` allows continuous values.
    ///   - label: Optional text displayed above the track.
    ///   - showValue: When `true`, the current value is shown as text.
    ///   - isDisabled: When `true`, the slider is non-interactive.
    public init(
        value: Binding<Double>,
        in range: ClosedRange<Double> = 0...1,
        step: Double? = nil,
        label: String? = nil,
        showValue: Bool = false,
        isDisabled: Bool = false
    ) {
        self._value = value
        self.range = range
        self.step = step.flatMap { $0.isFinite && $0 > 0 ? $0 : nil }
        self.label = label
        self.showValue = showValue
        self.isDisabled = isDisabled
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: LubaSliderTokens.labelSpacing) {
            labelRow
            sliderTrack
        }
        .opacity(isDisabled ? LubaMotion.disabledOpacity : 1)
        .disabled(isDisabled)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label ?? LubaStrings.slider)
        .accessibilityValue(formattedValue)
        .accessibilityAdjustableAction { direction in
            guard !isDisabled else { return }
            switch direction {
            case .increment: adjust(by: 1)
            case .decrement: adjust(by: -1)
            @unknown default: break
            }
        }
    }

    // MARK: - Subviews

    @ViewBuilder
    private var labelRow: some View {
        if label != nil || showValue {
            HStack {
                if let label = label {
                    Text(label)
                        .font(luba.fonts.bodySmall)
                        .foregroundStyle(luba.colors.textPrimary)
                }

                Spacer()

                if showValue {
                    Text(formattedValue)
                        .font(luba.fonts.code.weight(.medium))
                        .foregroundStyle(luba.colors.textSecondary)
                }
            }
        }
    }

    private var sliderTrack: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background track
                Capsule()
                    .fill(luba.colors.fill)
                    .frame(height: LubaSliderTokens.trackHeight)

                // Filled track
                Capsule()
                    .fill(luba.colors.accent)
                    .frame(width: filledWidth(for: geometry.size.width), height: LubaSliderTokens.trackHeight)

                // Thumb
                Circle()
                    .fill(luba.colors.surface)
                    .frame(width: LubaSliderTokens.thumbSize, height: LubaSliderTokens.thumbSize)
                    .overlay(
                        Circle()
                            .strokeBorder(luba.colors.accent, lineWidth: LubaSliderTokens.thumbBorderWidth)
                    )
                    .shadow(
                        color: Color.black.opacity(LubaSliderTokens.thumbShadowOpacity),
                        radius: LubaSliderTokens.thumbShadowRadius,
                        y: 1
                    )
                    .scaleEffect(isDragging ? LubaSliderTokens.thumbDragScale : 1.0)
                    .offset(x: thumbOffset(for: geometry.size.width))
                    .animation(luba.motion.decorative(LubaMotion.micro), value: isDragging)
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            #if os(tvOS)
            .focusable(!isDisabled)
            .onMoveCommand { direction in
                if direction == .right { adjust(by: 1) }
                if direction == .left { adjust(by: -1) }
            }
            #else
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        guard !isDisabled else { return }
                        isDragging = true
                        updateValue(for: gesture.location.x, in: geometry.size.width)
                    }
                    .onEnded { _ in
                        isDragging = false
                    }
            )
            #endif
        }
        .frame(height: max(LubaSliderTokens.thumbSize, luba.minimumTouchTarget))
    }

    // MARK: - Calculations

    private var formattedValue: String {
        if let step = step, step >= 1 {
            return String(format: "%.0f", value)
        } else {
            return String(format: "%.1f", value)
        }
    }

    private func adjust(by direction: Double) {
        guard !isDisabled else { return }
        let delta = step ?? (range.upperBound - range.lowerBound) / 10
        value = min(range.upperBound, max(range.lowerBound, value + delta * direction))
    }

    private var fraction: CGFloat {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        return CGFloat(min(1, max(0, (value - range.lowerBound) / span)))
    }

    private func filledWidth(for totalWidth: CGFloat) -> CGFloat {
        totalWidth * fraction
    }

    private func thumbOffset(for totalWidth: CGFloat) -> CGFloat {
        max(0, totalWidth - LubaSliderTokens.thumbSize) * fraction
    }

    private func updateValue(for position: CGFloat, in totalWidth: CGFloat) {
        guard totalWidth > 0 else { return }
        let percentage = max(0, min(1, position / totalWidth))
        var newValue = range.lowerBound + (range.upperBound - range.lowerBound) * Double(percentage)

        // Apply step if specified
        if let step = step {
            newValue = range.lowerBound + ((newValue - range.lowerBound) / step).rounded() * step
        }

        // Clamp to range
        newValue = max(range.lowerBound, min(range.upperBound, newValue))

        // Haptic at bounds
        if luba.hapticsEnabled {
            if (newValue == range.lowerBound || newValue == range.upperBound) && lastHapticValue != newValue {
                luba.haptics.trigger(.light)
            }
        }

        lastHapticValue = newValue
        value = newValue
    }
}

// MARK: - Preview

#Preview("Slider") {
    struct PreviewWrapper: View {
        @State private var value1: Double = 0.5
        @State private var value2: Double = 50

        var body: some View {
            VStack(spacing: 24) {
                LubaSlider(value: $value1, showValue: true)
                LubaSlider(value: $value2, in: 0...100, step: 1, label: "Volume", showValue: true)
                LubaSlider(value: .constant(30), in: 0...100, label: "Disabled", showValue: true, isDisabled: true)
            }
            .padding(20)
            .background(LubaColors.background)
        }
    }

    return PreviewWrapper()
}

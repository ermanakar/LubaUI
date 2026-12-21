//
//  LubaBadge.swift
//  LubaUI
//
//  A refined badge for status indicators and counts.
//
//  Design Decisions:
//  - Small: 11pt font, 4×8pt padding
//  - Medium: 12pt font, 5×10pt padding
//  - Corner: Full capsule
//  - Icon: Tightly spaced (3pt)
//

import SwiftUI
import LubaCore

// MARK: - Badge Style

/// Visual style for a badge.
public enum LubaBadgeStyle {
    /// Filled accent background with contrasting text.
    case accent
    /// Light accent background with accent text.
    case subtle
    /// Gray background with secondary text.
    case neutral
    /// Green background for positive status.
    case success
    /// Amber background for warning status.
    case warning
    /// Red background for error status.
    case error
}

/// Size variant for a badge.
public enum LubaBadgeSize {
    case small
    case medium
    
    /// The text role for the badge label — 11pt (small) / 12pt (medium) at the
    /// default content size, scaling with Dynamic Type from there.
    var role: LubaTextRole {
        switch self {
        case .small: return .caption2   // 11pt
        case .medium: return .caption   // 12pt
        }
    }

    var iconSize: CGFloat {
        switch self {
        case .small: return 10
        case .medium: return 11
        }
    }
    
    var verticalPadding: CGFloat {
        switch self {
        case .small: return 3
        case .medium: return 4
        }
    }
    
    var horizontalPadding: CGFloat {
        switch self {
        case .small: return 6
        case .medium: return 8
        }
    }
}

// MARK: - LubaBadge

/// A small status indicator or count label.
///
/// Badges are pill-shaped labels used for status indicators, counts, and categories.
///
/// ```swift
/// LubaBadge("New", style: .accent)
/// LubaBadge("3", style: .error, size: .small)
/// LubaBadge("Pro", style: .subtle, icon: Image(systemName: "crown"))
/// ```
public struct LubaBadge: View {
    @LubaEnvironment private var luba
    private let text: String
    private let style: LubaBadgeStyle
    private let size: LubaBadgeSize
    private let icon: Image?
    
    /// Creates a badge.
    ///
    /// - Parameters:
    ///   - text: The text to display.
    ///   - style: The visual style.
    ///   - size: The size variant.
    ///   - icon: Optional leading icon.
    public init(
        _ text: String,
        style: LubaBadgeStyle = .accent,
        size: LubaBadgeSize = .medium,
        icon: Image? = nil
    ) {
        self.text = text
        self.style = style
        self.size = size
        self.icon = icon
    }
    
    public var body: some View {
        HStack(spacing: 3) {
            if let icon = icon {
                icon
                    .font(.system(size: size.iconSize, weight: .medium))
            }
            
            Text(text)
                .font(luba.fonts(size.role).weight(.semibold))
        }
        .padding(.horizontal, size.horizontalPadding)
        .padding(.vertical, size.verticalPadding)
        .foregroundStyle(foregroundColor)
        .background(backgroundColor)
        .clipShape(Capsule())
        .accessibilityLabel(text)
        .accessibilityAddTraits(.isStaticText)
    }
    
    private var foregroundColor: Color {
        switch style {
        case .accent:
            return luba.colors.textOnAccent
        case .subtle:
            return luba.colors.accent
        case .neutral:
            return luba.colors.textSecondary
        case .success:
            return luba.colors.textOnSuccess
        case .warning:
            return luba.colors.textOnWarning
        case .error:
            return luba.colors.textOnError
        }
    }
    
    private var backgroundColor: Color {
        switch style {
        case .accent: return luba.colors.accent
        case .subtle: return luba.colors.accentSubtle
        case .neutral: return luba.colors.surfaceHover
        case .success: return luba.colors.success
        case .warning: return luba.colors.warning
        case .error: return luba.colors.error
        }
    }
}

// MARK: - Preview

#Preview("Badge") {
    VStack(spacing: 16) {
        HStack(spacing: 8) {
            LubaBadge("Accent", style: .accent)
            LubaBadge("Subtle", style: .subtle)
            LubaBadge("Neutral", style: .neutral)
        }
        
        HStack(spacing: 8) {
            LubaBadge("Success", style: .success)
            LubaBadge("Warning", style: .warning)
            LubaBadge("Error", style: .error)
        }
        
        HStack(spacing: 8) {
            LubaBadge("New", style: .accent, icon: Image(systemName: "sparkles"))
            LubaBadge("Pro", style: .subtle, icon: Image(systemName: "crown"))
            LubaBadge("3", style: .error, size: .small)
        }
    }
    .padding(20)
    .background(LubaColors.background)
}

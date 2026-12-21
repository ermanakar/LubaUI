import SwiftUI

/// Shape and type choices for a generated theme.
public enum LubaPersonality: String, CaseIterable, Sendable {
    case rounded, minimal, editorial

    public var radius: LubaThemeRadius {
        switch self {
        case .rounded: return .init(xs: 6, sm: 10, md: 16, lg: 20, xl: 28)
        case .minimal: return .init(xs: 2, sm: 4, md: 6, lg: 8, xl: 12)
        case .editorial: return .init(xs: 3, sm: 6, md: 10, lg: 14, xl: 20)
        }
    }

    func design(for role: LubaTextRole) -> Font.Design {
        if role == .code { return .monospaced }
        switch self {
        case .rounded: return .rounded
        case .minimal: return .default
        case .editorial:
            switch role {
            case .largeTitle, .title, .title2, .title3: return .serif
            default: return .default
            }
        }
    }
}

/// Spacing varies independently of minimum touch targets and text sizes.
public enum LubaDensity: String, CaseIterable, Sendable {
    case compact, comfortable, spacious

    public var spacing: LubaThemeSpacing {
        switch self {
        case .compact: return .init(xs: 4, sm: 6, md: 8, lg: 12, xl: 16, xxl: 24, xxxl: 32, huge: 48)
        case .comfortable: return .default
        case .spacious: return .init(xs: 6, sm: 10, md: 16, lg: 20, xl: 28, xxl: 40, xxxl: 56, huge: 72)
        }
    }
}

/// One appearance of a generated palette. Each value contains 24-bit sRGB
/// in 0xRRGGBB order. The seed can move toward black or white to keep text
/// readable over both its subtle wash and the deepest stock surface.
public struct LubaBrandPalette: Equatable, Sendable {
    public let background: UInt
    public let surface: UInt
    public let surfaceSecondary: UInt
    public let surfaceTertiary: UInt
    public let textPrimary: UInt
    public let textSecondary: UInt
    public let accent: UInt
    public let accentHover: UInt
    public let accentSubtle: UInt
    public let textOnAccent: UInt
    public let success: UInt
    public let successSubtle: UInt
    public let warning: UInt
    public let warningSubtle: UInt
    public let error: UInt
    public let errorSubtle: UInt
    public var textOnSuccess: UInt { textOnAccent }
    public var textOnWarning: UInt { textOnAccent }
    public var textOnError: UInt { textOnAccent }
    public var info: UInt { accent }
    public var infoSubtle: UInt { accentSubtle }

    public init(hex: UInt, dark: Bool, highContrast: Bool = false) {
        let ink: UInt = dark ? 0xFFFFFF : 0
        let paper: UInt = dark ? 0x171717 : 0xFFFFFF
        let deepest: UInt = dark ? 0x2A2A2A : 0xEFEFEF
        let primary: UInt = dark ? 0xF5F5F5 : 0x1A1A1A
        background = dark ? 0x0D0D0D : 0xFAFAFA
        surface = paper
        surfaceSecondary = dark ? 0x212121 : 0xF5F5F5
        surfaceTertiary = deepest
        textPrimary = highContrast ? ink : primary
        textSecondary = highContrast ? primary : (dark ? 0xB3B3B3 : 0x525252)
        textOnAccent = dark ? 0 : 0xFFFFFF

        func role(_ seed: UInt) -> (UInt, UInt) {
            let wash = Self.mix(paper, seed, percent: 10)
            let threshold = highContrast ? 7.0 : 4.5
            let a = LubaSRGB(hex: wash).luminance
            let b = LubaSRGB(hex: deepest).luminance
            // All channels move in the same direction. Find the smallest
            // integer step that passes both checks without rounding ratios.
            var lower: UInt = 0
            var upper: UInt = 100
            while lower < upper {
                let p = (lower + upper) / 2
                let color = Self.mix(seed, ink, percent: p)
                let l = LubaSRGB(hex: color).luminance
                if LubaSRGB.ratio(l, a) >= threshold && LubaSRGB.ratio(l, b) >= threshold {
                    upper = p
                } else {
                    lower = p + 1
                }
            }
            return (Self.mix(seed, ink, percent: lower), wash)
        }

        (accent, accentSubtle) = role(hex)
        accentHover = Self.mix(accent, ink, percent: 12)
        (success, successSubtle) = role(0x4A7C59)
        (warning, warningSubtle) = role(0xB8860B)
        (error, errorSubtle) = role(0xB54A4A)
    }

    private static func mix(_ a: UInt, _ b: UInt, percent: UInt) -> UInt {
        func channel(_ shift: Int) -> UInt {
            let start = (a >> shift) & 255
            let end = (b >> shift) & 255
            return (start * (100 - percent) + end * percent + 50) / 100
        }
        return channel(16) << 16 | channel(8) << 8 | channel(0)
    }
}

public extension LubaThemeConfiguration {
    /// Build a complete adaptive theme from the low 24 bits of an sRGB color.
    static func brand(
        hex: UInt,
        personality: LubaPersonality = .rounded,
        density: LubaDensity = .comfortable
    ) -> Self {
        brand(light: hex, dark: hex, personality: personality, density: density)
    }

    /// Build a theme from a SwiftUI color. Resolve each appearance separately.
    /// Translucent seeds are composited over the corresponding stock surface.
    static func brand(
        accent: Color,
        personality: LubaPersonality = .rounded,
        density: LubaDensity = .comfortable
    ) -> Self {
        func seed(_ scheme: ColorScheme) -> UInt {
            let backing = LubaSRGB(hex: scheme == .dark ? 0x171717 : 0xFFFFFF)
            return LubaSRGB(accent, scheme: scheme)?.over(backing).hex ?? 0x5F7360
        }
        return brand(light: seed(.light), dark: seed(.dark), personality: personality, density: density)
    }

    private static func brand(
        light: UInt, dark: UInt, personality: LubaPersonality, density: LubaDensity
    ) -> Self {
        Self(
            colors: .brand(light: light, dark: dark, highContrast: false),
            typography: LubaThemeTypography(personality: personality),
            spacing: density.spacing,
            radius: personality.radius,
            highContrastColors: .brand(light: light, dark: dark, highContrast: true)
        )
    }
}

extension LubaThemeColors {
    static func brand(light: UInt, dark: UInt, highContrast: Bool) -> Self {
        let day = LubaBrandPalette(hex: light, dark: false, highContrast: highContrast)
        let night = LubaBrandPalette(hex: dark, dark: true, highContrast: highContrast)
        func color(_ key: KeyPath<LubaBrandPalette, UInt>) -> Color {
            LubaColors.adaptive(light: Color(hex: day[keyPath: key]), dark: Color(hex: night[keyPath: key]))
        }
        let secondary = color(\.textSecondary)
        let onColor = color(\.textOnAccent)
        return Self(
            primary: color(\.textPrimary),
            secondary: secondary,
            accent: color(\.accent),
            textPrimary: color(\.textPrimary),
            textSecondary: secondary,
            accentHover: color(\.accentHover),
            accentSubtle: color(\.accentSubtle),
            textTertiary: highContrast ? secondary : LubaColors.adaptive(light: Color(hex: 0x696969), dark: Color(hex: 0x9E9E9E)),
            textOnAccent: onColor,
            border: highContrast ? secondary : LubaColors.border,
            borderStrong: highContrast ? color(\.textPrimary) : secondary,
            divider: highContrast ? secondary : LubaColors.border,
            success: color(\.success),
            successSubtle: color(\.successSubtle),
            warning: color(\.warning),
            warningSubtle: color(\.warningSubtle),
            error: color(\.error),
            errorSubtle: color(\.errorSubtle)
        )
    }
}

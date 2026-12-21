import SwiftUI
import XCTest
@testable import LubaCore
@testable import LubaComponents

final class BrandTests: XCTestCase {
    func testSharedBrandFixtures() throws {
        struct Vector: Decodable {
            let hex: String
            let dark, highContrast: Bool
            let expected: [String: String]
        }
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("mcp-server/tests/brand-vectors.json")
        let vectors = try JSONDecoder().decode([Vector].self, from: Data(contentsOf: url))
        XCTAssertGreaterThanOrEqual(vectors.count, 4)
        for vector in vectors {
            let seed = try XCTUnwrap(UInt(vector.hex.dropFirst(), radix: 16))
            let p = LubaBrandPalette(hex: seed, dark: vector.dark, highContrast: vector.highContrast)
            let raw = [
                "accent": p.accent, "accentHover": p.accentHover, "accentSubtle": p.accentSubtle,
                "surface": p.surface, "background": p.background, "surfaceSecondary": p.surfaceSecondary,
                "surfaceTertiary": p.surfaceTertiary, "textPrimary": p.textPrimary, "textSecondary": p.textSecondary,
                "textOnAccent": p.textOnAccent, "success": p.success, "successSubtle": p.successSubtle,
                "textOnSuccess": p.textOnSuccess, "warning": p.warning, "warningSubtle": p.warningSubtle,
                "textOnWarning": p.textOnWarning, "error": p.error, "errorSubtle": p.errorSubtle,
                "textOnError": p.textOnError, "info": p.info, "infoSubtle": p.infoSubtle
            ]
            XCTAssertEqual(raw.mapValues { String(format: "#%06X", UInt32($0)) }, vector.expected, vector.hex)
        }
    }

    func testGeneratedPairsCoverSeedExtremesAndPressedStates() {
        for seed in stride(from: UInt(0), through: 0xFFFFFF, by: 0x010101) {
            for dark in [false, true] {
                for highContrast in [false, true] {
                    let p = LubaBrandPalette(hex: seed, dark: dark, highContrast: highContrast)
                    for (foreground, background) in [
                        (p.accent, p.accentSubtle), (p.accent, p.surfaceTertiary),
                        (p.textOnAccent, p.accent), (p.textOnAccent, p.accentHover),
                        (p.textOnWarning, p.warning), (p.warning, p.warningSubtle),
                        (p.textOnSuccess, p.success), (p.success, p.successSubtle),
                        (p.textOnError, p.error), (p.error, p.errorSubtle)
                    ] {
                        let ratio = LubaSRGB.ratio(LubaSRGB(hex: foreground).luminance,
                                                   LubaSRGB(hex: background).luminance)
                        XCTAssertGreaterThanOrEqual(ratio, highContrast ? 7 : 4.5)
                    }
                }
            }
        }
    }

    func testResolvedForegroundsAcrossAppearances() {
        for scheme in [ColorScheme.light, .dark] {
            for theme in [LubaThemeConfiguration.default, .brand(accent: Color(hex: 0x2F5FD0)),
                          .brand(hex: 0xFFFF00), .brand(hex: 0x000000)] {
                for highContrast in [false, true] {
                    var config = LubaConfig()
                    config.highContrastMode = highContrast
                    let colors = LubaContext(theme: theme, config: config).colors
                    let required = highContrast ? 7.0 : 4.5
                    for pressed in [false, true] {
                        let context = LubaButtonStyleContext(isPressed: pressed, colorScheme: scheme, colors: colors)
                        for style: any LubaButtonStyling in [LubaPrimaryStyle(), LubaDestructiveStyle()] {
                            let ratio = LubaContrast.contrastRatio(
                                foreground: style.foregroundColor(in: context),
                                background: style.backgroundColor(in: context), canvas: colors.surface, scheme: scheme
                            )
                            XCTAssertGreaterThanOrEqual(ratio, required, "\(style) pressed=\(pressed) \(scheme)")
                        }
                    }
                    for role in [LubaSwipeActionColor.success, .warning, .error, .accent] {
                        let ratio = LubaContrast.contrastRatio(foreground: role.foreground(colors),
                            background: role.resolve(colors), canvas: colors.surface, scheme: scheme)
                        XCTAssertGreaterThanOrEqual(ratio, required, "\(role) \(scheme)")
                    }
                }
            }
        }
    }

    func testColorOverloadMatchesBytePaletteAndResolvesBothAppearances() {
        let seed = LubaColors.adaptive(light: Color(hex: 0x6750A4), dark: Color(hex: 0x437DCE))
        let theme = LubaThemeConfiguration.brand(accent: seed)
        for scheme in [ColorScheme.light, .dark] {
            #if os(watchOS)
            if scheme == .light { continue }
            #endif
            let dark = scheme == .dark
            for highContrast in [false, true] {
                var config = LubaConfig()
                config.highContrastMode = highContrast
                let c = LubaContext(theme: theme, config: config).colors
                let p = LubaBrandPalette(hex: dark ? 0x437DCE : 0x6750A4, dark: dark, highContrast: highContrast)
                for (color, expected) in [
                    (c.accent, p.accent), (c.accentHover, p.accentHover), (c.accentSubtle, p.accentSubtle),
                    (c.textOnAccent, p.textOnAccent), (c.textOnSuccess, p.textOnSuccess),
                    (c.textOnWarning, p.textOnWarning), (c.textOnError, p.textOnError)
                ] {
                    XCTAssertEqual(LubaSRGB(color, scheme: scheme)?.hex, expected)
                }
            }
        }
    }

    func testPersonalityRespectsBoldTextAndMonospacedCode() {
        let theme = LubaThemeConfiguration.brand(hex: 0x6750A4, personality: .editorial, density: .compact)
        XCTAssertEqual(theme.spacing.lg, 12)
        XCTAssertEqual(theme.radius.lg, 14)
        XCTAssertEqual(theme.typography.font(.title, config: .init()), .system(.title, design: .serif, weight: .bold))
        XCTAssertEqual(theme.typography.font(.title, config: .accessible), .system(.title, design: .serif, weight: .heavy))
        XCTAssertEqual(theme.typography.font(.code, config: .init()), .system(.footnote, design: .monospaced, weight: .regular))
        XCTAssertEqual(LubaDensity.spacious.spacing.lg, 20)
        XCTAssertEqual(LubaPersonality.minimal.radius.lg, 8)
    }

    func testAccentedForegroundAndExplicitOverrides() {
        for seed: UInt in [0x2F5FD0, 0xA84832, 0xDDDDDD, 0xFFFFFF, 0x000000, 0x777777] {
            let colors = LubaThemeColors.accented(Color(hex: seed))
            for fill in [colors.accent, colors.accentHover] {
                for scheme in [ColorScheme.light, .dark] {
                    let value = LubaContrast.contrastRatio(foreground: colors.textOnAccent,
                                                            background: fill, canvas: colors.surface, scheme: scheme)
                    XCTAssertGreaterThanOrEqual(value, 4.5)
                }
            }
        }
        XCTAssertEqual(LubaThemeColors.accented(.blue, onAccent: .pink).textOnAccent, .pink)
        XCTAssertEqual(LubaThemeColors(success: .pink).statusForegrounds(success: .purple).textOnSuccess, .purple)
    }

    func testTranslucentForegroundAndBackground() {
        for tint in [Color.white.opacity(0.1), Color.black.opacity(0.1)] {
            let palette = LubaThemeColors.accented(tint)
            for scheme in [ColorScheme.light, .dark] {
                let pressed = LubaContrast.contrastRatio(foreground: palette.textOnAccent,
                    background: palette.accentHover, canvas: palette.surface, scheme: scheme)
                XCTAssertGreaterThanOrEqual(pressed, 4.5)
            }
        }
        XCTAssertEqual(LubaContrast.contrastRatio(foreground: .clear, background: .white), 1)
        XCTAssertEqual(LubaContrast.contrastRatio(foreground: .black.opacity(0.5), background: .white),
                       3.977, accuracy: 0.01)
        XCTAssertEqual(LubaContrast.contrastRatio(foreground: .white, background: .black.opacity(0.5), canvas: .black),
                       21, accuracy: 0.01)
        XCTAssertEqual(LubaContrast.contrastRatio(foreground: .white, background: .black.opacity(0.5), canvas: .white),
                       3.977, accuracy: 0.01)
    }
}

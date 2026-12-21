#if os(iOS)
import SwiftUI
import XCTest
import LubaUI

/// Deliberately excludes network images, clocks, animation and platform text editors.
/// See Scripts/check-visuals.sh to compare the rendered PNGs with reviewed fixtures.
final class VisualRegressionTests: XCTestCase {
    @MainActor
    func testThemeMatrix() throws {
        for dark in [false, true] {
            for large in [false, true] {
                for (name, theme) in [
                    ("meadow", LubaThemeConfiguration.brand(hex: 0x42654B, personality: .rounded)),
                    ("clay", LubaThemeConfiguration.brand(hex: 0xFFB88A, personality: .editorial, density: .compact))
                ] {
                    let id = "\(name)-\(dark ? "dark" : "light")-\(large ? "ax3" : "body")"
                    let image = try render(theme, dark: dark, large: large)
                    XCTAssertEqual(image.size.width, 360, id)
                    // The AX3 rendering needs room for two lines of body copy,
                    // stacked badges and a two-line button label.
                    XCTAssertGreaterThan(image.size.height, large ? 600 : 250, id)
                    let attachment = XCTAttachment(
                        data: try XCTUnwrap(image.pngData()), uniformTypeIdentifier: "public.png"
                    )
                    attachment.name = id
                    attachment.lifetime = .keepAlways
                    add(attachment)
                }
            }
        }
    }

    @MainActor
    private func render(_ theme: LubaThemeConfiguration, dark: Bool, large: Bool) throws -> UIImage {
        let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
        var result: UIImage?
        traits.performAsCurrent {
            let content = Fixture()
                .frame(width: 360)
                .lubaTheme(theme)
                .lubaConfig { $0.animationsEnabled = false }
                .environment(\.colorScheme, dark ? .dark : .light)
                .environment(\.locale, Locale(identifier: "en_US"))
                .dynamicTypeSize(large ? .accessibility3 : .large)
            let renderer = ImageRenderer(content: content)
            renderer.scale = 1
            result = renderer.uiImage
        }
        return try XCTUnwrap(result)
    }
}

private struct Fixture: View {
    @LubaEnvironment private var luba

    var body: some View {
        VStack(alignment: .leading, spacing: luba.spacing.lg) {
            Text("Field journal")
                .font(luba.fonts.title)
                .foregroundStyle(luba.colors.textPrimary)
            LubaCard(elevation: .flat) {
                VStack(alignment: .leading, spacing: luba.spacing.md) {
                    Text("Meadow survey").font(luba.fonts.headline)
                        .foregroundStyle(luba.colors.textPrimary)
                    Text("Three of four sites visited").font(luba.fonts.body)
                        .foregroundStyle(luba.colors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    LubaProgressBar(value: 0.75)
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: luba.spacing.sm) { badges }.fixedSize()
                        VStack(alignment: .leading, spacing: luba.spacing.sm) { badges }
                    }
                }
            }
            LubaToggle(isOn: .constant(true), label: "Auto-save")
            LubaButton("Open field observations", fullWidth: true) {}
        }
        .padding(luba.spacing.lg)
        .fixedSize(horizontal: false, vertical: true)
        .background(luba.colors.background)
    }

    @ViewBuilder private var badges: some View {
        LubaBadge("Saved", style: .success)
        LubaBadge("Review", style: .warning)
        LubaBadge("Missing", style: .error)
    }
}
#endif

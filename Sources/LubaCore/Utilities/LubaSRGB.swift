import SwiftUI

/// Nonlinear sRGB channels. Composite alpha before converting to linear light.
struct LubaSRGB {
    let r: Double
    let g: Double
    let b: Double
    let alpha: Double

    private init(_ r: Double, _ g: Double, _ b: Double, _ alpha: Double = 1) {
        self.r = min(1, max(0, r))
        self.g = min(1, max(0, g))
        self.b = min(1, max(0, b))
        self.alpha = min(1, max(0, alpha))
    }

    init(hex: UInt) {
        self.init(Double((hex >> 16) & 255) / 255, Double((hex >> 8) & 255) / 255, Double(hex & 255) / 255)
    }

    init?(_ color: Color, scheme: ColorScheme?) {
        if let scheme, #available(iOS 17, macOS 14, tvOS 17, watchOS 10, *) {
            var environment = EnvironmentValues()
            environment.colorScheme = scheme
            let c = color.resolve(in: environment)
            self.init(Double(c.red), Double(c.green), Double(c.blue), Double(c.opacity))
            return
        }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        #if canImport(UIKit)
        var uiColor = UIColor(color)
        #if !os(watchOS)
        if let scheme {
            uiColor = uiColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: scheme == .dark ? .dark : .light))
        }
        #endif
        guard uiColor.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        #elseif canImport(AppKit)
        var resolved: NSColor?
        if let scheme, let appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua) {
            appearance.performAsCurrentDrawingAppearance { resolved = NSColor(color).usingColorSpace(.sRGB) }
        } else {
            resolved = NSColor(color).usingColorSpace(.sRGB)
        }
        guard let resolved else { return nil }
        resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
        #else
        return nil
        #endif
        self.init(Double(r), Double(g), Double(b), Double(a))
    }

    var hex: UInt {
        UInt((r * 255).rounded()) << 16 | UInt((g * 255).rounded()) << 8 | UInt((b * 255).rounded())
    }

    func over(_ opaqueBackground: Self) -> Self {
        func channel(_ value: Double, _ background: Double) -> Double {
            value * alpha + background * (1 - alpha)
        }
        return Self(channel(r, opaqueBackground.r), channel(g, opaqueBackground.g), channel(b, opaqueBackground.b))
    }

    var luminance: Double {
        func linear(_ v: Double) -> Double {
            v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    }

    static func ratio(_ a: Double, _ b: Double) -> Double {
        (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }
}

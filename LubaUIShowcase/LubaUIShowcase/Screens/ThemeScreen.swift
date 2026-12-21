import SwiftUI
import LubaUI

/// The preview is a child view so its environment reads resolve *below* `.lubaTheme`.
struct ThemeScreen: View {
    @State private var selectedTheme = "Sage"
    private let themes = ["Sage", "Ocean", "Warm", "Mono"]

    @State private var personality = LubaPersonality.rounded
    @State private var density = LubaDensity.comfortable
    @State private var increasedContrast = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var seed: UInt {
        switch selectedTheme {
        case "Ocean": return 0x2F5FD0
        case "Warm": return 0xA84832
        case "Mono": return 0x2B2B2B
        default: return 0x5F7360
        }
    }

    private var code: String {
        let hex = String(format: "0x%06X", UInt32(seed))
        let theme = ".lubaTheme(.brand(hex: \(hex), personality: .\(personality.rawValue), density: .\(density.rawValue)))"
        return increasedContrast ? theme + ".lubaConfig { $0.highContrastMode = true }" : theme
    }

    @ViewBuilder
    private var themePicker: some View {
        let picker = Picker("Accent", selection: $selectedTheme) {
            ForEach(themes, id: \.self) { Text($0).tag($0) }
        }
        if typeSize.isAccessibilitySize { picker.pickerStyle(.menu) }
        else { picker.pickerStyle(.segmented) }
    }

    var body: some View {
        ShowcaseScreen("Theming") {
            ShowcaseHeader(title: "Theming", description: "Choose an accent, type style and spacing. Copy the Swift code to use your theme.")

            themePicker

            VStack(alignment: .leading, spacing: LubaSpacing.sm) {
                Picker("Personality", selection: $personality) {
                    ForEach(LubaPersonality.allCases, id: \.self) { Text($0.rawValue.capitalized).tag($0) }
                }
                Picker("Density", selection: $density) {
                    ForEach(LubaDensity.allCases, id: \.self) { Text($0.rawValue.capitalized).tag($0) }
                }
                Toggle("Increase contrast", isOn: $increasedContrast)
            }
            .pickerStyle(.menu)

            ThemePreview()
                .lubaTheme(.brand(hex: seed, personality: personality, density: density))
                .lubaConfig { $0.highContrastMode = increasedContrast }
            CopyableCode(code: code)

            DemoSection(title: "Inside the subtree") {
                CodeBlock {
                    Text("@LubaEnvironment private var luba")
                    Text(".foregroundStyle(luba.colors.accent)")
                    Text(".padding(luba.spacing.lg)")
                }
            }

            PhilosophyCard(
                icon: "paintpalette",
                title: "A palette is more than one color",
                description: "A generated theme adjusts the accent separately for light and dark surfaces. Increase Contrast switches to an alternate palette. Check the result with your own backgrounds."
            )
        }
    }
}

private struct ThemePreview: View {
    @LubaEnvironment private var luba
    @State private var notifications = true
    @State private var saved = false
    @State private var selected = "Design"
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: luba.spacing.lg) {
            LubaCard {
                VStack(alignment: .leading, spacing: luba.spacing.lg) {
                    HStack(spacing: luba.spacing.md) {
                        LubaCircledIcon("leaf", size: .md, style: .subtle)
                        VStack(alignment: .leading, spacing: luba.spacing.xs) {
                            Text("Studio workspace")
                                .font(luba.fonts.title3)
                                .foregroundStyle(luba.colors.textPrimary)
                            Text("A little room to make things.")
                                .font(luba.fonts.caption)
                                .foregroundStyle(luba.colors.textSecondary)
                        }
                        Spacer(minLength: 0)
                    }

                    LubaDivider()
                    HStack {
                        Text("Spring collection")
                            .font(luba.fonts.headline)
                            .foregroundStyle(luba.colors.textPrimary)
                        Spacer()
                        LubaBadge("In progress", style: .accent)
                    }
                    Text("Six of eight details, ready to go.")
                        .font(luba.fonts.body)
                        .foregroundStyle(luba.colors.textSecondary)
                    LubaProgressBar(value: 0.75, showLabel: true)
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: luba.spacing.sm) { choices }.fixedSize()
                        VStack(alignment: .leading, spacing: luba.spacing.sm) { choices }
                    }
                    LubaDivider()
                    LubaToggle(isOn: $notifications, label: "Project updates")
                    LubaButton(saved ? "Changes saved" : "Save changes", icon: Image(systemName: saved ? "checkmark" : "arrow.right"), fullWidth: true) {
                        saved.toggle()
                    }
                }
            }
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: luba.spacing.sm))
                : AnyLayout(HStackLayout(spacing: luba.spacing.sm))
            layout {
                ForEach(["Accent", "Surface", "Text"], id: \.self) { role in
                    HStack(spacing: luba.spacing.xs) {
                        Circle()
                            .fill(role == "Accent" ? luba.colors.accent : role == "Surface" ? luba.colors.accentSubtle : luba.colors.textPrimary)
                            .frame(width: 10, height: 10)
                        Text(role).font(luba.fonts.caption)
                    }
                }
            }
            .foregroundStyle(luba.colors.textSecondary)

            let ratio = LubaContrast.contrastRatio(foreground: luba.colors.textOnAccent, background: luba.colors.accent,
                                                    canvas: luba.colors.surface, scheme: scheme)
            Text(String(format: "Button label contrast · %.2f:1", ratio))
                .font(luba.fonts.caption)
                .foregroundStyle(luba.colors.textSecondary)
        }
    }

    private var choices: some View {
        ForEach(["Design", "Build", "Review"], id: \.self) { label in
            LubaChip(label, isSelected: selected == label, onTap: { selected = label })
        }
    }
}

#Preview {
    NavigationStack { ThemeScreen() }
}

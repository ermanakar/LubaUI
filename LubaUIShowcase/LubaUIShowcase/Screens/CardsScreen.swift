//
//  CardsScreen.swift
//  LubaUIShowcase
//
//  Refined card showcase — demonstrating composability.
//

import SwiftUI
import LubaUI

struct CardsScreen: View {
    @LubaEnvironment private var luba
    @State private var selectedCard: Int?

    var body: some View {
        ShowcaseScreen("Cards") {
            // Header
            ShowcaseHeader(
                title: "Cards",
                description: "Elevated containers that become tappable through composition."
            )
                
            // Elevations
            DemoSection(title: "Elevations") {
                VStack(spacing: LubaSpacing.lg) {
                    cardDemo(elevation: .flat, name: "Flat", subtitle: "No shadow")
                    cardDemo(elevation: .low, name: "Low", subtitle: "Subtle depth")
                    cardDemo(elevation: .medium, name: "Medium", subtitle: "Moderate emphasis")
                    cardDemo(elevation: .high, name: "High", subtitle: "Maximum prominence")
                }
            }
                
            // Styles
            DemoSection(title: "Styles") {
                VStack(spacing: LubaSpacing.md) {
                    LubaCard(elevation: .low, style: .filled) {
                        cardContent("Filled", "Default solid background")
                    }

                    LubaCard(elevation: .flat, style: .outlined) {
                        cardContent("Outlined", "Border, no shadow")
                    }

                    LubaCard(elevation: .flat, style: .ghost) {
                        cardContent("Ghost", "Minimal, transparent")
                    }
                }
            }

            DemoSection(title: "Pressable Cards") {
                VStack(alignment: .leading, spacing: luba.spacing.md) {
                    Text("Choose one card. Each is the label of a native button.")
                        .font(luba.fonts.bodySmall)
                        .foregroundStyle(luba.colors.textSecondary)
                    ForEach(1...3, id: \.self) { option in
                        optionButton(option)
                    }
                }
            }

            DemoSection(title: "Composition Pattern") {
                CodeBlock {
                    Text("""
                    Button {
                        selectedCard = 1
                    } label: {
                        LubaCard { Text("Option 1") }
                    }
                    .buttonStyle(LubaPressableButtonStyle())
                    .accessibilityAddTraits(
                        selectedCard == 1 ? .isSelected : []
                    )
                    """)
                    .foregroundStyle(luba.colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                }
            }
                
            // Real-World: User Profile Card
            DemoSection(title: "User Profile Example") {
                LubaCard(elevation: .low) {
                    VStack(spacing: LubaSpacing.lg) {
                        HStack(spacing: LubaSpacing.md) {
                            LubaAvatar(name: "Sarah Chen", size: .medium)

                            VStack(alignment: .leading, spacing: LubaSpacing.xxs) {
                                Text("Sarah Chen")
                                    .font(LubaTypography.headline)
                                    .foregroundStyle(LubaColors.textPrimary)
                                Text("Product Designer")
                                    .font(LubaTypography.caption)
                                    .foregroundStyle(LubaColors.textSecondary)
                            }

                            Spacer()
                        }

                        Text("Creating thoughtful digital experiences with a focus on accessibility and delight.")
                            .font(LubaTypography.body)
                            .foregroundStyle(LubaColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        HStack(spacing: LubaSpacing.sm) {
                            LubaButton("Follow", style: .primary, size: .small) { }
                            LubaButton("Message", style: .secondary, size: .small) { }
                        }
                    }
                }
            }

            // Real-World: Pricing Card
            DemoSection(title: "Pricing Card Example") {
                LubaCard(elevation: .medium) {
                    VStack(spacing: LubaSpacing.lg) {
                        VStack(spacing: LubaSpacing.xs) {
                            Text("Pro")
                                .font(LubaTypography.caption)
                                .foregroundStyle(LubaColors.accent)
                                .textCase(.uppercase)
                                .tracking(1)

                            HStack(alignment: .firstTextBaseline, spacing: LubaSpacing.xs) {
                                Text("$29")
                                    .font(LubaTypography.largeTitle)
                                    .foregroundStyle(LubaColors.textPrimary)
                                Text("/month")
                                    .font(LubaTypography.caption)
                                    .foregroundStyle(LubaColors.textSecondary)
                            }
                        }

                        LubaDivider()

                        VStack(alignment: .leading, spacing: LubaSpacing.sm) {
                            featureCheck("Unlimited projects")
                            featureCheck("Priority support")
                            featureCheck("Advanced analytics")
                            featureCheck("Custom branding")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        LubaButton("Get Started", style: .primary, fullWidth: true) { }
                    }
                }
            }
        }
    }
    
    private func optionButton(_ option: Int) -> some View {
        let selected = selectedCard == option
        return Button {
            guard !selected else { return }
            selectedCard = option
            luba.haptics.trigger(.selection)
        } label: {
            LubaCard(elevation: selected ? .medium : .low) {
                HStack(spacing: luba.spacing.md) {
                    Text("Option \(option)")
                        .font(luba.fonts.headline)
                        .foregroundStyle(luba.colors.textPrimary)
                    Spacer()
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(selected ? luba.colors.accent : luba.colors.textSecondary)
                        .accessibilityHidden(true)
                }
            }
            .lubaMinTouchTarget(luba)
            .contentShape(Rectangle())
        }
        .buttonStyle(LubaPressableButtonStyle(scale: LubaMotion.pressScaleProminent))
        .accessibilityLabel("Option \(option)")
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("cards.option.\(option)")
    }

    private func cardDemo(elevation: LubaCardElevation, name: String, subtitle: String) -> some View {
        LubaCard(elevation: elevation) {
            HStack {
                VStack(alignment: .leading, spacing: LubaSpacing.xs) {
                    Text(name)
                        .font(LubaTypography.headline)
                        .foregroundStyle(LubaColors.textPrimary)
                    Text(subtitle)
                        .font(LubaTypography.caption)
                        .foregroundStyle(LubaColors.textSecondary)
                }
                Spacer()
            }
        }
    }

    private func cardContent(_ title: String, _ subtitle: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: LubaSpacing.xs) {
                Text(title)
                    .font(LubaTypography.headline)
                    .foregroundStyle(LubaColors.textPrimary)
                Text(subtitle)
                    .font(LubaTypography.caption)
                    .foregroundStyle(LubaColors.textSecondary)
            }
            Spacer()
        }
    }

    private func featureCheck(_ text: String) -> some View {
        HStack(spacing: LubaSpacing.sm) {
            Image(systemName: "checkmark")
                .font(LubaTypography.custom(size: 12, weight: .semibold))
                .foregroundStyle(LubaColors.accent)
            Text(text)
                .font(LubaTypography.body)
                .foregroundStyle(LubaColors.textSecondary)
        }
    }
}

#Preview {
    NavigationStack {
        CardsScreen()
    }
}

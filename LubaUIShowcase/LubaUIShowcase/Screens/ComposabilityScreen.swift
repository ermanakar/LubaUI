//
//  ComposabilityScreen.swift
//  LubaUIShowcase
//

import SwiftUI
import LubaUI

struct ComposabilityScreen: View {
    @LubaEnvironment private var luba
    @State private var isExpanded = false
    @State private var usePressable = true
    @State private var useShimmer = false
    @State private var useGlass = false
    @State private var useExpandable = false
    @State private var mixExpanded = false
    @State private var demoCount = 0
    @State private var glassCount = 0

    var body: some View {
        ShowcaseScreen("Composability") {
            ShowcaseHeader(
                title: "Composability",
                description: "Start with a native button. Add press feedback, expansion and a shared theme."
            )

            DemoSection(title: "Stacking primitives") {
                Button {
                    isExpanded.toggle()
                    luba.haptics.trigger(.light)
                } label: {
                    LubaCard(elevation: .low) {
                        VStack(alignment: .leading, spacing: luba.spacing.sm) {
                            HStack {
                                LubaCircledIcon("hand.tap.fill", size: .sm, style: .subtle)
                                    .accessibilityHidden(true)
                                Text("Pressable + Expandable")
                                    .font(luba.fonts.headline)
                                    .foregroundStyle(luba.colors.textPrimary)
                                Spacer()
                                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                    .foregroundStyle(luba.colors.accent)
                                    .accessibilityHidden(true)
                            }
                            Text(isExpanded ? "Hide details" : "Show details")
                                .font(luba.fonts.bodySmall)
                                .foregroundStyle(luba.colors.textSecondary)
                        }
                    }
                    .lubaMinTouchTarget(luba)
                    .contentShape(Rectangle())
                }
                .buttonStyle(LubaPressableButtonStyle())
                .accessibilityLabel("Pressable and expandable details")
                .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
                .accessibilityIdentifier("composition.details")
                .lubaExpandable(isExpanded: $isExpanded) {
                    LubaCard(elevation: .flat, style: .outlined) {
                        Text("The button handles activation. Its style adds press feedback and the expandable modifier reveals this detail.")
                            .font(luba.fonts.bodySmall)
                            .foregroundStyle(luba.colors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }

            DemoSection(title: "Mix & match") {
                LubaCard(elevation: .flat, style: .outlined) {
                    VStack(spacing: 0) {
                        LubaToggle(isOn: $usePressable, label: "Press feedback")
                        LubaDivider()
                        LubaToggle(isOn: $useShimmer, label: "Shimmer")
                        LubaDivider()
                        LubaToggle(isOn: $useGlass, label: "Glass")
                        LubaDivider()
                        LubaToggle(isOn: $useExpandable, label: "Expandable")
                            .accessibilityIdentifier("composition.expandable")
                    }
                }
                demoCard
            }

            DemoSection(title: "Glass and press feedback") {
                glassButton
            }

            DemoSection(title: "How it works") {
                CodeBlock {
                    Text("""
                    Button("Show details") {
                        expanded.toggle()
                    }
                    .buttonStyle(LubaPressableButtonStyle())
                    .accessibilityValue(
                        expanded ? "Expanded" : "Collapsed"
                    )
                    .lubaExpandable(isExpanded: $expanded) {
                        Text("More details")
                    }
                    """)
                    .foregroundStyle(luba.colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                }
                CopyableCode(code: "view.lubaShimmerable(isLoading: true)")
                CopyableCode(code: "view.lubaGlass(.subtle)")
            }
        }
    }

    private var demoCard: some View {
        Button {
            if usePressable { luba.haptics.trigger(.light) }
            if useExpandable {
                mixExpanded.toggle()
            } else {
                demoCount += 1
            }
        } label: {
            LubaCard(elevation: .low, style: useGlass ? .glass : .filled) {
                VStack(alignment: .leading, spacing: luba.spacing.sm) {
                    Text("Demo card")
                        .font(luba.fonts.headline)
                        .foregroundStyle(luba.colors.textPrimary)
                    Text(useExpandable ? (mixExpanded ? "Hide details" : "Show details") : "Increase count · \(demoCount)")
                        .font(luba.fonts.bodySmall)
                        .foregroundStyle(luba.colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .lubaShimmerable(isLoading: useShimmer)
            .lubaMinTouchTarget(luba)
            .contentShape(Rectangle())
        }
        .buttonStyle(LubaPressableButtonStyle(scale: usePressable ? LubaMotion.pressScale : 1))
        .accessibilityLabel(useExpandable ? "Demo card details" : "Increase demo card count")
        .accessibilityValue(useExpandable ? (mixExpanded ? "Expanded" : "Collapsed") : demoCount.formatted())
        .accessibilityIdentifier("composition.demo")
        .lubaExpandable(isExpanded: $mixExpanded) {
            LubaCard(elevation: .flat, style: .outlined) {
                Text("Expansion works even with press feedback turned off.")
                    .font(luba.fonts.bodySmall)
                    .foregroundStyle(luba.colors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .onChange(of: useExpandable) { enabled in
            if !enabled { mixExpanded = false }
        }
    }

    private var glassButton: some View {
        Button {
            glassCount += 1
            luba.haptics.trigger(.light)
        } label: {
            HStack(spacing: luba.spacing.sm) {
                VStack(alignment: .leading, spacing: luba.spacing.xs) {
                    Text("Glass card")
                        .font(luba.fonts.headline)
                        .foregroundStyle(luba.colors.textPrimary)
                    Text("Increase count · \(glassCount)")
                        .font(luba.fonts.bodySmall)
                        .foregroundStyle(luba.colors.textSecondary)
                }
                Spacer()
                Image(systemName: "hand.tap.fill")
                    .font(luba.fonts.title2)
                    .foregroundStyle(luba.colors.accent)
                    .accessibilityHidden(true)
            }
            .padding(luba.spacing.lg)
            .lubaMinTouchTarget(luba)
            .lubaGlass()
            .contentShape(Rectangle())
        }
        .buttonStyle(LubaPressableButtonStyle())
        .accessibilityLabel("Increase glass card count")
        .accessibilityValue(glassCount.formatted())
        .accessibilityIdentifier("composition.glass")
        .padding(luba.spacing.lg)
        .background(
            LinearGradient(
                colors: [luba.colors.accentSubtle, luba.colors.infoSubtle, luba.colors.accentSubtle],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: luba.radius.md, style: .continuous)
        )
    }
}

#Preview {
    NavigationStack {
        ComposabilityScreen()
    }
}

//
//  PressableScreen.swift
//  LubaUIShowcase
//

import SwiftUI
import LubaUI

struct PressableScreen: View {
    @LubaEnvironment private var luba
    @State private var tapCount = 0
    @State private var heartFilled = false
    @State private var selectedCard: Int?

    var body: some View {
        ShowcaseScreen("Pressable") {
            ShowcaseHeader(
                title: "Pressable",
                description: "Use a native button for keyboard and VoiceOver activation. Add LubaPressableButtonStyle for press feedback."
            )

            DemoSection(title: "Favorite") {
                Button {
                    heartFilled.toggle()
                    luba.haptics.trigger(.light)
                } label: {
                    VStack(spacing: luba.spacing.sm) {
                        Image(systemName: heartFilled ? "heart.fill" : "heart")
                            .font(luba.fonts.largeTitle)
                        Text(heartFilled ? "Added to favorites" : "Add to favorites")
                            .font(luba.fonts.headline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(luba.colors.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, luba.spacing.lg)
                    .lubaMinTouchTarget(luba)
                    .contentShape(Rectangle())
                }
                .buttonStyle(LubaPressableButtonStyle())
                .accessibilityLabel("Favorite")
                .accessibilityAddTraits(heartFilled ? .isSelected : [])
                .accessibilityHint(heartFilled ? "Removes from favorites" : "Adds to favorites")
                .accessibilityIdentifier("pressable.favorite")
            }

            DemoSection(title: "Choose one card") {
                VStack(spacing: luba.spacing.md) {
                    ForEach(1...3, id: \.self) { option in
                        optionButton(option)
                    }
                }
            }

            DemoSection(title: "Custom scale and haptics") {
                Button {
                    tapCount += 1
                    luba.haptics.trigger(.medium)
                } label: {
                    VStack(spacing: luba.spacing.md) {
                        Text(tapCount.formatted())
                            .font(luba.fonts.largeTitle)
                            .foregroundStyle(luba.colors.accent)
                            .padding(luba.spacing.lg)
                            .frame(minWidth: 100, minHeight: 100)
                            .background(luba.colors.accentSubtle, in: Capsule())
                        Text("Increase count")
                            .font(luba.fonts.headline)
                            .foregroundStyle(luba.colors.textPrimary)
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(LubaPressableButtonStyle(scale: 0.9))
                .accessibilityLabel("Increase count")
                .accessibilityValue(tapCount.formatted())
                .accessibilityIdentifier("pressable.increment")

                Text("This button scales to 90% and plays a medium haptic. Turn on Reduce Motion to try it without scaling.")
                    .font(luba.fonts.caption)
                    .foregroundStyle(luba.colors.textSecondary)
            }

            DemoSection(title: "Usage") {
                CodeBlock {
                    Text("""
                    Button("Increase count") {
                        count += 1
                        luba.haptics.trigger(.medium)
                    }
                    .buttonStyle(LubaPressableButtonStyle())
                    .accessibilityValue(count.formatted())
                    """)
                    .foregroundStyle(luba.colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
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
            LubaCard(elevation: selected ? .medium : .flat, style: selected ? .filled : .outlined) {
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
        .accessibilityIdentifier("pressable.option.\(option)")
    }
}

#Preview {
    NavigationStack {
        PressableScreen()
    }
}

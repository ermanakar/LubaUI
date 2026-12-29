//
//  EmptyStatesScreen.swift
//  LubaUIShowcase
//
//  Composed empty state patterns using LubaUI components.
//

import SwiftUI
import LubaUI

struct EmptyStatesScreen: View {
    @State private var favoritesOnly = true

    var body: some View {
        ShowcaseScreen("Empty States") {
            ShowcaseHeader(
                title: "Empty States",
                description: "Composed patterns for when there's nothing to show — keep users informed and give them a next step."
            )

            DemoSection(title: "Simple") {
                LubaCard(elevation: .low) {
                    LubaEmptyState("No items yet", message: "Items you add will appear here.")
                }
            }

            DemoSection(title: "With Action") {
                LubaCard(elevation: .low) {
                    if favoritesOnly {
                        LubaEmptyState(
                            "No matching files",
                            message: "None of your files are marked as favorites.",
                            systemImage: "magnifyingglass"
                        ) {
                            LubaButton("Clear Filters", style: .secondary) {
                                favoritesOnly = false
                            }
                        }
                    } else {
                        VStack(alignment: .leading, spacing: LubaSpacing.lg) {
                            LubaMetricGroup([
                                .init("Files", value: "18"),
                                .init("Favorites", value: "0")
                            ])
                            LubaButton("Show Favorites", style: .secondary) {
                                favoritesOnly = true
                            }
                        }
                    }
                }
            }

            // Onboarding
            DemoSection(title: "Onboarding") {
                LubaCard(elevation: .low) {
                    VStack(spacing: LubaSpacing.lg) {
                        ZStack {
                            Circle()
                                .fill(LubaColors.accentSubtle)
                                .frame(width: 80, height: 80)
                            Image(systemName: "wand.and.stars")
                                .font(LubaTypography.custom(size: 32, weight: .regular))
                                .foregroundStyle(LubaColors.accent)
                        }

                        VStack(spacing: LubaSpacing.xs) {
                            Text("Welcome to Your Workspace")
                                .font(LubaTypography.title3)
                                .foregroundStyle(LubaColors.textPrimary)

                            Text("Create your first project to get started. We'll guide you through the setup.")
                                .font(LubaTypography.body)
                                .foregroundStyle(LubaColors.textSecondary)
                                .multilineTextAlignment(.center)
                        }

                        VStack(spacing: LubaSpacing.sm) {
                            LubaButton("Create Project", style: .primary, icon: Image(systemName: "plus"), fullWidth: true) { }
                            LubaButton("Browse Templates", style: .ghost) { }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, LubaSpacing.lg)
                }
            }

            // Error State
            DemoSection(title: "Error State") {
                LubaCard(elevation: .low) {
                    VStack(spacing: LubaSpacing.lg) {
                        LubaCircledIcon("wifi.slash", size: .xl, style: .subtle)

                        VStack(spacing: LubaSpacing.xs) {
                            Text("Connection Lost")
                                .font(LubaTypography.headline)
                                .foregroundStyle(LubaColors.textPrimary)

                            Text("Check your internet connection and try again.")
                                .font(LubaTypography.body)
                                .foregroundStyle(LubaColors.textSecondary)
                                .multilineTextAlignment(.center)
                        }

                        LubaButton("Retry", style: .primary, icon: Image(systemName: "arrow.clockwise")) { }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, LubaSpacing.lg)
                }
            }

            // Permission
            DemoSection(title: "Permission Request") {
                LubaCard(elevation: .low) {
                    VStack(spacing: LubaSpacing.lg) {
                        LubaCircledIcon("camera.fill", size: .xl, style: .subtle)

                        VStack(spacing: LubaSpacing.xs) {
                            Text("Camera Access")
                                .font(LubaTypography.headline)
                                .foregroundStyle(LubaColors.textPrimary)

                            Text("Allow camera access to scan QR codes and take photos for your profile.")
                                .font(LubaTypography.body)
                                .foregroundStyle(LubaColors.textSecondary)
                                .multilineTextAlignment(.center)
                        }

                        VStack(spacing: LubaSpacing.sm) {
                            LubaButton("Allow Camera", style: .primary, fullWidth: true) { }
                            LubaButton("Not Now", style: .ghost) { }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, LubaSpacing.lg)
                }
            }

            // Philosophy
            PhilosophyCard(
                icon: "lightbulb",
                title: "Every State Matters",
                description: "Empty states are opportunities — to guide, educate, and delight. A thoughtful empty state turns confusion into confidence. Always provide context and a clear next action."
            )
        }
    }
}

#Preview {
    NavigationStack {
        EmptyStatesScreen()
    }
}

//
//  LongPressableScreen.swift
//  LubaUIShowcase
//

import SwiftUI
import LubaUI

struct LongPressableScreen: View {
    @LubaEnvironment private var luba
    @State private var deleteCount = 0
    @State private var unlockCount = 0
    @State private var likeCount = 0
    @State private var developerMode = false
    @State private var confirmDelete = false

    var body: some View {
        ShowcaseScreen("Long Pressable") {
            ShowcaseHeader(
                title: "Long Pressable",
                description: "Hold an icon or use the button beside it. Both paths perform the same action. Release early to cancel a hold."
            )

            DemoSection(title: "Progress ring") {
                LubaCard(elevation: .flat, style: .outlined) {
                    actionRow(
                        title: "Unlock",
                        value: "Unlocks \(unlockCount)",
                        identifier: "unlock",
                        action: unlock
                    ) {
                        holdIcon("lock.fill", color: luba.colors.accent)
                            .lubaLongPressable(duration: 1.5, showProgress: true, progressSize: 56, action: unlock)
                    }
                }
            }

            DemoSection(title: "Standalone hold control") {
                LubaCard(elevation: .flat, style: .outlined) {
                    actionRow(
                        title: "Like",
                        value: "Likes \(likeCount)",
                        identifier: "like",
                        action: like
                    ) {
                        LubaLongPressButton(icon: "heart.fill", duration: 0.5, action: like)
                    }
                }
            }

            DemoSection(title: "Confirm a deletion") {
                LubaCard(elevation: .low) {
                    VStack(alignment: .leading, spacing: luba.spacing.lg) {
                        Text("Hold the bin for two seconds or choose Delete. Both open the same confirmation. This demo only changes a counter.")
                            .font(luba.fonts.bodySmall)
                            .foregroundStyle(luba.colors.textSecondary)
                        actionRow(
                            title: "Delete",
                            value: "Confirmed deletions \(deleteCount)",
                            identifier: "delete",
                            role: .destructive,
                            feedback: .warning,
                            action: requestDelete
                        ) {
                            holdIcon("trash.fill", color: luba.colors.error)
                                .lubaLongPressable(
                                    duration: 2,
                                    showProgress: true,
                                    progressSize: 56,
                                    hapticOnComplete: .warning,
                                    action: requestDelete
                                )
                        }
                    }
                }
                .alert("Delete the sample item?", isPresented: $confirmDelete) {
                    Button("Cancel", role: .cancel) {}
                    Button("Delete", role: .destructive) {
                        deleteCount += 1
                        luba.haptics.trigger(.success)
                        LubaAnnounce.message("Sample item deleted")
                    }
                    .accessibilityIdentifier("longpress.confirmDelete")
                } message: {
                    Text("No account or stored data will be affected.")
                }
            }

            DemoSection(title: "Developer shortcut") {
                LubaCard(elevation: .low) {
                    VStack(alignment: .leading, spacing: luba.spacing.lg) {
                        Text("Hold the avatar for three seconds to switch developer mode for this demo.")
                            .font(luba.fonts.bodySmall)
                            .foregroundStyle(luba.colors.textSecondary)
                        actionRow(
                            title: "Toggle developer mode",
                            value: developerMode ? "Developer mode on" : "Developer mode off",
                            identifier: "developer",
                            action: toggleDeveloperMode
                        ) {
                            LubaAvatar(name: "LubaUI", size: .medium)
                                .lubaMinTouchTarget(luba)
                                .contentShape(Rectangle())
                                .lubaLongPressable(duration: 3, action: toggleDeveloperMode)
                        }
                        if developerMode {
                            Text("LubaUI \(LubaUI.version)")
                                .font(luba.fonts.code)
                                .foregroundStyle(luba.colors.textPrimary)
                        }
                    }
                }
            }

            DemoSection(title: "Usage") {
                CodeBlock {
                    Text("""
                    HStack {
                        Image(systemName: "lock")
                            .lubaMinTouchTarget(luba)
                            .accessibilityHidden(true)
                            .lubaLongPressable { unlock() }
                        Button("Unlock") { unlock() }
                            .buttonStyle(LubaPressableButtonStyle())
                    }
                    """)
                    .foregroundStyle(luba.colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                }
                Text("Hide the duplicate gesture target from VoiceOver only when the same action has a visible, accessible button.")
                    .font(luba.fonts.caption)
                    .foregroundStyle(luba.colors.textSecondary)
            }
        }
    }

    private func holdIcon(_ symbol: String, color: Color) -> some View {
        Image(systemName: symbol)
            .font(luba.fonts.title2)
            .foregroundStyle(color)
            .padding(luba.spacing.md)
            .frame(minWidth: 64, minHeight: 64)
            .lubaMinTouchTarget(luba)
            .background(luba.colors.surfaceSecondary, in: Circle())
            .contentShape(Rectangle())
    }

    // The hold primitive supplies its own haptic. Only the native button needs one here.
    private func actionRow<Hold: View>(
        title: String, value: String, identifier: String,
        role: ButtonRole? = nil, feedback: LubaHapticStyle = .success,
        action: @escaping () -> Void,
        @ViewBuilder hold: () -> Hold
    ) -> some View {
        HStack(spacing: luba.spacing.lg) {
            hold()
                .accessibilityHidden(true)
            Button(role: role) {
                luba.haptics.trigger(feedback)
                action()
            } label: {
                VStack(alignment: .leading, spacing: luba.spacing.xs) {
                    Text(title)
                        .font(luba.fonts.headline)
                        .foregroundStyle(role == .destructive ? luba.colors.error : luba.colors.accent)
                        .underline()
                    Text(value)
                        .font(luba.fonts.caption)
                        .foregroundStyle(luba.colors.textSecondary)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: luba.minimumTouchTarget, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(LubaPressableButtonStyle())
            .accessibilityLabel(title)
            .accessibilityValue(value)
            .accessibilityIdentifier("longpress.\(identifier)")
        }
    }

    private func unlock() { unlockCount += 1 }
    private func like() { likeCount += 1 }
    private func requestDelete() { confirmDelete = true }
    private func toggleDeveloperMode() { developerMode.toggle() }
}

#Preview {
    NavigationStack {
        LongPressableScreen()
    }
}

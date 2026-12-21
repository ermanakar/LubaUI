import SwiftUI
import LubaUI

/// An editing session with a saved value, a draft and explicit reset confirmation.
struct SettingsPattern: View {
    @LubaEnvironment private var luba

    private struct Preferences: Equatable {
        var name = "Rhine meadows"
        var reminders = true
        var weeklyDigest = false
    }

    @State private var saved = Preferences()
    @State private var draft = Preferences()
    @State private var confirmingReset = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: luba.spacing.lg) {
                Text("Preferences").font(luba.fonts.largeTitle).accessibilityAddTraits(.isHeader)
                LubaCard {
                    LubaTextField("Project name", text: $draft.name, error: nameError)
                }
                LubaCard {
                    VStack(alignment: .leading, spacing: luba.spacing.md) {
                        Text("Notifications").font(luba.fonts.headline).accessibilityAddTraits(.isHeader)
                        LubaToggle(isOn: $draft.reminders, label: "Field reminders")
                        LubaDivider()
                        LubaToggle(isOn: $draft.weeklyDigest, label: "Weekly summary")
                    }
                }
                if draft == saved {
                    Label("All changes saved", systemImage: "checkmark.circle.fill")
                        .font(luba.fonts.body)
                        .foregroundStyle(luba.colors.success)
                        .frame(maxWidth: .infinity, minHeight: luba.minimumTouchTarget)
                        .accessibilityElement(children: .combine)
                } else {
                    LubaButton("Save changes", isDisabled: nameError != nil, fullWidth: true) {
                        saved = draft
                    }
                }
                LubaButton("Reset preferences", style: .ghost, fullWidth: true) {
                    confirmingReset = true
                }
                .confirmationDialog("Reset all preferences?", isPresented: $confirmingReset,
                                    titleVisibility: .visible) {
                    Button("Reset preferences", role: .destructive) {
                        saved = Preferences()
                        draft = saved
                    }
                    Button("Cancel", role: .cancel) {}
                }
                Text("Changes last for this preview session.")
                    .font(luba.fonts.caption).foregroundStyle(luba.colors.textSecondary)
            }
            .padding(luba.spacing.lg)
        }
    }

    private var nameError: String? {
        draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Enter a name to save this project." : nil
    }
}

private struct SettingsPreview: PreviewProvider {
    static var previews: some View { SettingsPattern() }
}

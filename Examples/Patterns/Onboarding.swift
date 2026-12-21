import SwiftUI
import LubaUI

struct OnboardingPattern: View {
    @LubaEnvironment private var luba
    @State private var step = 0
    @AccessibilityFocusState private var readingTitle: Bool
    private let pages = [
        ("map", "Choose a place", "Find a trail nearby or search for a place you know."),
        ("arrow.down.circle", "Keep a local copy", "Download your maps before you head out of signal."),
        ("pencil.and.outline", "Collect observations", "Add notes along the way and review them when you return.")
    ]

    var body: some View {
        let finished = step == pages.count
        let page = finished ? ("checkmark.circle", "Ready for the trail", "Your introduction is complete.") : pages[step]
        ScrollView {
            VStack(alignment: .leading, spacing: luba.spacing.xl) {
                LubaProgressBar(value: Double(min(step + 1, pages.count)) / Double(pages.count))
                    .accessibilityLabel("Introduction")
                    .accessibilityValue(finished ? "Complete" : "Step \(step + 1) of \(pages.count)")
                Image(systemName: page.0)
                    .font(luba.fonts.largeTitle)
                    .foregroundStyle(luba.colors.accent)
                    .padding(luba.spacing.xl)
                    .background(luba.colors.accentSubtle, in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: luba.spacing.md) {
                    Text(page.1).font(luba.fonts.largeTitle)
                        .accessibilityAddTraits(.isHeader).accessibilityFocused($readingTitle)
                    Text(page.2).font(luba.fonts.body).foregroundStyle(luba.colors.textSecondary)
                }
                .id(step)
                .transition(luba.motion.transition(.move(edge: .trailing)))
                .onAppear { readingTitle = true }
                LubaButton(finished ? "Start over" : step == pages.count - 1 ? "Finish" : "Continue",
                           fullWidth: true) {
                    luba.motion.run(LubaMotion.stateAnimation) {
                        step = finished ? 0 : min(step + 1, pages.count)
                    }
                }
                if step > 0 && !finished {
                    LubaButton("Back", style: .ghost, fullWidth: true) {
                        luba.motion.run(LubaMotion.stateAnimation) { step = max(step - 1, 0) }
                    }
                }
            }
            .padding(luba.spacing.xl)
        }
    }
}

private struct OnboardingPreview: PreviewProvider {
    static var previews: some View { OnboardingPattern() }
}

import SwiftUI
import LubaUI

/// Sample plan review. This example performs no billing or entitlement changes.
struct SubscriptionPattern: View {
    @LubaEnvironment private var luba
    private enum Plan: String {
        case monthly = "Monthly · €4 per month"
        case annual = "Annual · €36 per year"
    }
    @State private var plan = Plan.annual
    @State private var reviewing = false
    @State private var confirmed: Plan?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: luba.spacing.lg) {
                Text("Journal Plus").font(luba.fonts.largeTitle).accessibilityAddTraits(.isHeader)
                if let selection = confirmed {
                    LubaAlert("No purchase was made.", style: .success, title: selection.rawValue)
                    LubaButton("Review other plans", style: .secondary) { confirmed = nil }
                } else {
                    LubaCard {
                        VStack(alignment: .leading, spacing: luba.spacing.md) {
                            Label("Offline map collections", systemImage: "map")
                            Label("Unlimited notebooks", systemImage: "books.vertical")
                            Label("Export to PDF", systemImage: "doc")
                        }
                        .font(luba.fonts.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    LubaRadioGroup(selection: $plan, options: [
                        (value: .monthly, label: Plan.monthly.rawValue),
                        (value: .annual, label: Plan.annual.rawValue)
                    ])
                    Text("Sample prices. No payment will be taken.")
                        .font(luba.fonts.bodySmall).foregroundStyle(luba.colors.textSecondary)
                    LubaButton("Review plan", fullWidth: true) { reviewing = true }
                        .confirmationDialog("Confirm demo selection?", isPresented: $reviewing,
                                            titleVisibility: .visible) {
                            Button(plan.rawValue) { confirmed = plan }
                            Button("Cancel", role: .cancel) {}
                        } message: {
                            Text("This preview cannot start a subscription.")
                        }
                }
            }
            .padding(luba.spacing.lg)
        }
    }
}

private struct SubscriptionPreview: PreviewProvider {
    static var previews: some View { SubscriptionPattern() }
}

import SwiftUI
import LubaUI

/// A weekly summary calculated from one collection of checked tasks.
struct DashboardPattern: View {
    @LubaEnvironment private var luba
    @State private var completed: Set<String> = ["Map the route", "Pack field guides"]
    @State private var hideDone = false
    private let tasks = ["Map the route", "Pack field guides", "Check trail access", "Download maps"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: luba.spacing.lg) {
                Text("This week").font(luba.fonts.largeTitle).accessibilityAddTraits(.isHeader)
                LubaCard {
                    VStack(alignment: .leading, spacing: luba.spacing.md) {
                        Label("Trip preparation", systemImage: "backpack")
                            .font(luba.fonts.headline).foregroundStyle(luba.colors.accent)
                        Text("\(completed.count) of \(tasks.count) complete")
                            .font(luba.fonts.title).monospacedDigit()
                        LubaProgressBar(value: Double(completed.count) / Double(tasks.count))
                            .accessibilityHidden(true)
                        if completed.count == tasks.count {
                            LubaBadge("Ready for the trail", style: .success)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                LubaToggle(isOn: $hideDone, label: "Hide completed tasks")
                ForEach(tasks.filter { !hideDone || !completed.contains($0) }, id: \.self) { task in
                    LubaCheckbox(isChecked: Binding(
                        get: { completed.contains(task) },
                        set: { done in
                            if done { completed.insert(task) } else { completed.remove(task) }
                        }
                    ), label: task)
                }
                if completed.count == tasks.count && hideDone {
                    LubaButton("Show completed tasks", style: .secondary) { hideDone = false }
                }
            }
            .padding(luba.spacing.lg)
        }
    }
}

private struct DashboardPreview: PreviewProvider {
    static var previews: some View { DashboardPattern() }
}

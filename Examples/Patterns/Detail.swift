import SwiftUI
import LubaUI

/// A fictional field record. Keep essential information above the disclosure.
struct DetailPattern: View {
    @LubaEnvironment private var luba
    @State private var saved = false
    @State private var expanded = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: luba.spacing.lg) {
                LubaBadge("Field record", style: .subtle, icon: Image(systemName: "leaf"))
                Text("Rhine meadows").font(luba.fonts.largeTitle).accessibilityAddTraits(.isHeader)
                Text("Open grassland beside a slow bend in the river.")
                    .font(luba.fonts.body).foregroundStyle(luba.colors.textSecondary)
                LubaCard {
                    VStack(alignment: .leading, spacing: luba.spacing.md) {
                        Label("Habitat", systemImage: "map").font(luba.fonts.caption)
                        Text("Floodplain meadow").font(luba.fonts.headline)
                        LubaDivider()
                        Label("Observation", systemImage: "binoculars").font(luba.fonts.caption)
                        Text("Yellow iris in flower").font(luba.fonts.headline)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                LubaExpandableCard(isExpanded: $expanded) {
                    Text("Survey notes").font(luba.fonts.headline)
                } content: {
                    Text("The last survey followed the river path in May. The island remains unsurveyed.")
                        .font(luba.fonts.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                LubaButton(saved ? "Remove from saved places" : "Save place",
                           style: saved ? .secondary : .primary,
                           icon: Image(systemName: saved ? "bookmark.fill" : "bookmark"), fullWidth: true) {
                    saved.toggle()
                }
            }
            .padding(luba.spacing.lg)
        }
    }
}

private struct DetailPreview: PreviewProvider {
    static var previews: some View { DetailPattern() }
}

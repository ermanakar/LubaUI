import SwiftUI
import LubaUI

/// The search delay stands in for a cancellable data request.
struct SearchResultsPattern: View {
    @LubaEnvironment private var luba
    @State private var query = ""
    @State private var onlySaved = false
    @State private var saved: Set<String> = ["Rhine meadows"]
    @State private var loadedQuery = ""
    private let sites = ["Rhine meadows", "River forest", "Heathland", "South ridge"]

    private var results: [String] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return sites.filter { site in
            (!onlySaved || saved.contains(site)) &&
                (term.isEmpty || site.localizedCaseInsensitiveContains(term))
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: luba.spacing.lg) {
                Text("Explore places").font(luba.fonts.largeTitle).accessibilityAddTraits(.isHeader)
                LubaSearchBar(text: $query, placeholder: "Search places")
                    .task(id: query) { [query] in
                        do { try await Task.sleep(nanoseconds: 300_000_000) } catch { return }
                        if !Task.isCancelled { loadedQuery = query }
                    }
                LubaToggle(isOn: $onlySaved, label: "Saved places only")
                if loadedQuery != query {
                    ProgressView("Searching places")
                } else if results.isEmpty {
                    LubaAlert("Try a different name or clear the filters.", title: "No places found")
                    LubaButton("Clear filters", style: .secondary) {
                        query = ""
                        onlySaved = false
                    }
                } else {
                    ForEach(results, id: \.self) { site in
                        Button {
                            if !saved.insert(site).inserted { saved.remove(site) }
                        } label: {
                            LubaCard(style: .outlined) {
                                HStack(spacing: luba.spacing.md) {
                                    Text(site).font(luba.fonts.headline).foregroundStyle(luba.colors.textPrimary)
                                    Spacer(minLength: 0)
                                    Image(systemName: saved.contains(site) ? "bookmark.fill" : "bookmark")
                                        .foregroundStyle(luba.colors.accent)
                                }
                                .contentShape(Rectangle())
                            }
                        }
                        .buttonStyle(LubaPressableButtonStyle())
                        .accessibilityLabel(site)
                        .accessibilityValue(saved.contains(site) ? "Saved" : "Unsaved")
                        .accessibilityHint(saved.contains(site) ? "Remove from saved places" : "Save this place")
                    }
                }
            }
            .padding(luba.spacing.lg)
        }
    }
}

private struct SearchResultsPreview: PreviewProvider {
    static var previews: some View { SearchResultsPattern() }
}

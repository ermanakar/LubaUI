import SwiftUI
import LubaUI

/// An in-memory cache and simulated network. Replace the delay with an async repository call.
struct OfflinePattern: View {
    @LubaEnvironment private var luba
    @State private var connected = false
    @State private var cached = ["Rhine meadows", "River forest"]
    @State private var phase = Phase.cached

    private enum Phase { case cached, refreshing, failed, current }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: luba.spacing.lg) {
                Text("Saved maps").font(luba.fonts.largeTitle).accessibilityAddTraits(.isHeader)
                LubaToggle(isOn: $connected, label: "Simulate network access")
                switch phase {
                case .failed:
                    LubaAlert(connected ? "Network access restored. Retry to update your saved maps."
                              : "Your saved maps are still available. Enable network access and retry.",
                              style: connected ? .info : .error,
                              title: connected ? "Ready to retry" : "Refresh failed")
                case .current where connected:
                    LubaAlert("All maps are up to date.", style: .success)
                case .refreshing:
                    ProgressView("Checking for updates")
                default:
                    LubaAlert("Showing maps stored on this device.",
                              style: connected ? .info : .warning, title: connected ? "Local copy" : "Offline")
                }
                ForEach(cached, id: \.self) { place in
                    LubaCard {
                        Label(place, systemImage: "map").font(luba.fonts.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                LubaButton(phase == .failed ? "Retry" : "Refresh maps",
                           isDisabled: phase == .refreshing, fullWidth: true) {
                    phase = .refreshing
                }
            }
            .padding(luba.spacing.lg)
        }
        .task(id: phase) {
            guard phase == .refreshing else { return }
            do { try await Task.sleep(nanoseconds: 650_000_000) } catch { return }
            guard !Task.isCancelled else { return }
            if connected {
                cached = ["Rhine meadows", "River forest", "South ridge"]
                phase = .current
            } else {
                phase = .failed
            }
        }
    }
}

private struct OfflinePreview: PreviewProvider {
    static var previews: some View { OfflinePattern() }
}

# Screen patterns

Open [LubaUIShowcase](../../LubaUIShowcase/LubaUIShowcase.xcodeproj) on an
iPhone simulator and select **Patterns**. Change the theme while a task is
in progress to see which state belongs to the view. To use one screen in
your app, link the LubaUI product, copy that Swift file to your target and
open its preview. Each file includes its own sample data.

```swift
import SwiftUI
import LubaUI

struct Journal: View {
    var body: some View {
        DashboardPattern()
            .lubaTheme(.brand(hex: 0x42654B, personality: .rounded))
    }
}
```

The example above uses the 0.4 source preview. For a 0.3.0 app, keep the
existing theme and render `DashboardPattern()` directly.

| Screen | Try it | Check with VoiceOver or larger text |
| --- | --- | --- |
| [Authentication](Authentication.swift) | Switch modes and submit an incomplete form. | Find the error and verify secure entry. |
| [Settings](Settings.swift) | Edit the draft, cancel a reset, then confirm one. | Listen to each toggle value and the destructive action. |
| [Onboarding](Onboarding.swift) | Go back, finish, then start over. | Follow step changes with Reduce Motion on. |
| [Search results](SearchResults.swift) | Change the query quickly, filter, then clear it. | Find saved items without relying on color. |
| [Dashboard](Dashboard.swift) | Complete a task and watch the total change. | Check task states and totals at accessibility sizes. |
| [Detail](Detail.swift) | Reveal the notes and save the record. | Verify expanded and collapsed states and the full save label. |
| [Subscription](Subscription.swift) | Compare plans, then dismiss the review. | Check the price, interval and selected plan together. |
| [Offline](Offline.swift) | Refresh cached maps, simulate failure and retry. | Find the offline message and retry action. |

All data stays in memory. Use sample credentials only. Connect your own
authentication, persistence, StoreKit and network services before shipping.

## Keeping the examples in sync

Run `python3 Scripts/patterns.py` from the repository root after changing a
screen. The local MCP server's `get_pattern` tool reads the generated catalog.
Run `bash Scripts/check-examples.sh` to typecheck the screens and detect drift.

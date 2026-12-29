# LubaUI

**A SwiftUI design system used in [Wirkraum](#in-a-complete-app).** Set a theme
once and your buttons, fields, and cards pick up its colors, type, and spacing.
Add press feedback or expandable details to a view you already have.

[Get started](#get-started) · [Swift Package Index](https://swiftpackageindex.com/ermanakar/LubaUI) · [MCP setup](#for-coding-agents) · [Interactive demo](https://shopofluba.de/lubaui) · [Guide](docs/Guide.md) · [API docs](Sources/LubaUI/LubaUI.docc/LubaUI.md)

**LubaUI in 40 seconds** · Unmute for narration.

https://github.com/user-attachments/assets/e22963ea-ef7f-4609-b3a5-6b4775638acf

[Download MP4](assets/showcase/lubaui.mp4?raw=true) · [Transcript and credits](assets/showcase/video.md) · Video made with [Brag](https://github.com/latent-spaces/brag)

## Explore LubaUI 0.4

**LubaUI 0.4.1** removes redundant VoiceOver stops on field labels and icons.
Explore generated themes and eight
[interactive screen examples](Examples/Patterns). In Xcode, add this folder as
a local package, or open the [showcase project](LubaUIShowcase/LubaUIShowcase.xcodeproj)
and choose **Patterns → Dashboard**. Use the palette menu to change the type and
corners while keeping your progress.

Copy [Dashboard.swift](Examples/Patterns/Dashboard.swift) to your target and apply a theme outside the screen.

```swift
DashboardPattern()
    .lubaTheme(.brand(hex: 0x6750A4, personality: .rounded, density: .comfortable))
```

Generated themes adapt to light, dark and increased contrast. The optional
[MCP 1.5.1 server](#for-coding-agents) can return the same Swift
source, generate a palette and review a view. See the [migration guide](docs/MigratingTo0.4.md)
for behavior changes and platform fallbacks.

For the local 0.5 preview, try [summaries and recovery](docs/Guide.md#summaries-and-recovery-in-05).
The showcase demonstrates expandable notices, exact coverage counts,
adaptive metrics and clearing filters from a selection or an empty search.

## Get started

Use **0.4.1** for the VoiceOver field fix, adaptive themes and eight screen examples.

In Xcode, choose **File → Add Package Dependencies** and paste
`https://github.com/ermanakar/LubaUI.git`. Select **LubaUI** for the full library.

Or add the dependency to `Package.swift` with Swift Package Manager.

```swift
.package(url: "https://github.com/ermanakar/LubaUI.git", from: "0.4.1")
```

### Choose what you need

Add one product to your target and import it in your Swift files.

| Product | When to use it |
| --- | --- |
| `LubaCore` | Keep your own views and add themes, typography, motion, haptics, and interactions. |
| `LubaComponents` | Use ready-made controls and containers together with Core. |
| `LubaUI` | Import both modules through a single name. Existing non-chart imports keep working. |

[Release notes](https://github.com/ermanakar/LubaUI/releases/tag/0.4.1) · [Migrating to 0.4](docs/MigratingTo0.4.md) · [All releases](https://github.com/ermanakar/LubaUI/releases)

Version 0.3.0 removed the chart wrappers and styling modifier. Use Swift Charts
directly. Existing theme palette settings still work with custom views.

### Try a themed form

```swift
import SwiftUI
import LubaUI

struct SettingsExample: View {
    @LubaEnvironment private var luba
    @State private var name = ""
    @State private var notifications = true

    var body: some View {
        LubaCard {
            VStack(alignment: .leading, spacing: luba.spacing.lg) {
                Text("Preferences")
                    .font(luba.fonts.title)
                    .foregroundStyle(luba.colors.textPrimary)
                LubaTextField("Name", text: $name)
                LubaToggle(isOn: $notifications, label: "Notifications")
            }
        }
        .padding(luba.spacing.xl)
        .lubaTheme(colors: .accented(.indigo))
    }
}
```

The [example source](Examples/SettingsExample.swift) is typechecked in CI.

## For coding agents

Use [lubaui-mcp 1.5.1 on npm](https://www.npmjs.com/package/lubaui-mcp/v/1.5.1)
with LubaUI 0.4.1. Its 15 tools cover theme
generation, screen patterns, code review and token lookup. Only the Swift
package goes in your app.

With Node.js 20 or later, configure your MCP client to run this command over stdio.

```sh
npx -y lubaui-mcp@1.5.1
```

For LubaUI 0.3.0, use [MCP 1.4.0 on npm](https://www.npmjs.com/package/lubaui-mcp/v/1.4.0)
with `npx -y lubaui-mcp@1.4.0`.

Try `lookup_token` with the query `card padding`. The first match is
`LubaSpacing.lg`, which defaults to 16 pt. Use `luba.spacing.lg` in a view
so a custom theme can change that value.

[MCP setup and tools](mcp-server/README.md) · [Plain-text agent reference](llms.txt)

## Explore the showcase

In the **0.3.0** showcase, switch from Sage to Ocean and watch the button,
progress bar, and toggle change together. Open the composition example to
try press feedback and expansion on a native SwiftUI button.

<table>
  <tr>
    <td width="33%"><a href="assets/showcase/theme-sage.png"><img src="assets/showcase/theme-sage.png" alt="Shared foundation: Cards, chips, progress, and a toggle in one composition." width="250" /></a></td>
    <td width="33%"><a href="assets/showcase/theme-ocean.png"><img src="assets/showcase/theme-ocean.png" alt="Your own identity: The same view with an ocean palette and tighter spacing." width="250" /></a></td>
    <td width="33%"><a href="assets/showcase/theme-dark.png"><img src="assets/showcase/theme-dark.png" alt="Light to dark: Semantic surfaces and text follow the color scheme." width="250" /></a></td>
  </tr>
  <tr>
    <td><strong>Shared foundation</strong><br />Cards, chips, progress, and a toggle in one composition.</td>
    <td><strong>Your own identity</strong><br />The same view with an ocean palette and tighter spacing.</td>
    <td><strong>Light to dark</strong><br />Semantic surfaces and text follow the color scheme.</td>
  </tr>
  <tr>
    <td width="33%"><a href="assets/showcase/forms.png"><img src="assets/showcase/forms.png" alt="Forms that guide: Persistent labels, validation, and grouped preferences." width="250" /></a></td>
    <td width="33%"><a href="assets/showcase/buttons.png"><img src="assets/showcase/buttons.png" alt="Everyday controls: Semantic styles, configurable targets, and scalable type." width="250" /></a></td>
    <td width="33%"><a href="assets/showcase/composition.png"><img src="assets/showcase/composition.png" alt="Behaviors that compose: Native activation, press feedback, and expandable detail." width="250" /></a></td>
  </tr>
  <tr>
    <td><strong>Forms that guide</strong><br />Persistent labels, validation, and grouped preferences.</td>
    <td><strong>Everyday controls</strong><br />Semantic styles, configurable targets, and scalable type.</td>
    <td><strong>Behaviors that compose</strong><br />Native activation, press feedback, and expandable detail.</td>
  </tr>
</table>

[Run the showcase](LubaUIShowcase/README.md) · [Capture notes and validation example](assets/showcase/README.md)

## In a complete app

[Wirkraum](https://shopofluba.de/wirkraum-app) uses LubaUI cards, tabs, and
badges to explore Natura 2000 sites offline. These screens use its own theme
and sample data from the **0.2.0** integration.
[View Wirkraum on the German App Store](https://apps.apple.com/de/app/wirkraum/id6800497200).

<table>
  <tr>
    <td width="25%"><a href="assets/in-use/results.png"><img src="assets/in-use/results.png" alt="Repeated result cards and status badges" width="200" /></a></td>
    <td width="25%"><a href="assets/in-use/dossier.png"><img src="assets/in-use/dossier.png" alt="Detail view with tabs, search, and summary cards" width="200" /></a></td>
    <td width="25%"><a href="assets/in-use/projects.png"><img src="assets/in-use/projects.png" alt="Saved example project with provenance and a resume action" width="200" /></a></td>
    <td width="25%"><a href="assets/in-use/sources.png"><img src="assets/in-use/sources.png" alt="Source-status warning, information cards, and links" width="200" /></a></td>
  </tr>
  <tr>
    <td><strong>Results</strong><br />Repeated cards and badges.</td>
    <td><strong>Detail</strong><br />Tabs, search, and type hierarchy.</td>
    <td><strong>Saved work</strong><br />Supporting details and actions.</td>
    <td><strong>Sources</strong><br />Alerts, information cards, and links.</td>
  </tr>
</table>

[About these application screenshots](assets/in-use/README.md)

## What you can build with it

| Layer | Use it for |
| --- | --- |
| **Themes** | Colors, typography, spacing, and radii that resolve from the view environment. |
| **Components** | Buttons, fields, cards, selection controls, alerts, and loading states. |
| **Primitives** | Press feedback, swipe actions, long-press confirmation, expansion, shimmer, and material surfaces. |
| **Motion policy** | Resolve animation against the app configuration and the system Reduce Motion setting. |
| **Localization** | Built-in UI and accessibility strings in English and German. |

Read the [component guide](docs/Guide.md#components) for the catalog and the
[theming guide](docs/Guide.md#theming) to bring your own palette.

### Accessibility in context

Text roles support Dynamic Type, and the motion policy honors Reduce Motion.
In 0.4, chip and tab labels wrap at accessibility sizes. At standard
sizes compact labels may truncate. Interactive screens still need
VoiceOver, keyboard, contrast, and touch-target checks in the app that uses them.
See [release notes](CHANGELOG.md#030--2026-10-15) for the chip and field
fixes after 0.2.0.

For an accessible tappable card, use a native `Button` with
`LubaPressableButtonStyle`. The lower-level `.lubaPressable()` gesture modifier
provides pointer/touch feedback without native button semantics. Keep independent
actions outside the button label. Pair swipe and long-press shortcuts with a
visible button so VoiceOver and keyboard users get the same confirmation flow.

## Platforms and verification

The package declares iOS 16+, macOS 13+, watchOS 9+, tvOS 16+, and visionOS 1+.
Swift 5.9+ and Xcode 15+ are the package baseline.

The [verification workflow](.github/workflows/ci.yml) tests the package on macOS,
builds the library against installed simulator SDKs, exercises three downstream
consumers, typechecks the MCP examples and tests the packed server.
It also checks the showcase accessibility tree and audits our Swift examples
with the same MCP rules developers use. [CI scope](docs/CI.md) explains when
documentation changes skip Apple builds. The [release procedure](docs/ReleasePlan.md)
covers visual baselines and the [hands-on device review](docs/AccessibilityQA.md).

## Contributing

Start with [the architecture reference](llms.txt) and [the guide](docs/Guide.md).
Read theme values through `@LubaEnvironment`, route animation through
`luba.motion`, and localize built-in strings in both shipped languages.

```sh
swift test
bash Scripts/check-examples.sh
bash Scripts/check-consumers.sh
cd mcp-server && npm ci && npm test
```

## License

The library is [MIT licensed](LICENSE). See the [video credits](assets/showcase/video.md#credits)
and [Wirkraum asset notes](assets/in-use/README.md) for separate media licenses.

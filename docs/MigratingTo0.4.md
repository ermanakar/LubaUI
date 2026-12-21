# Migrating from 0.3 to the 0.4 source preview

This guide covers the local Swift **0.4.0-preview.1** and MCP
**1.5.0-preview.1** checkouts. Published Swift **0.3.0** and MCP **1.4.0**
remain available independently. Use a local Swift package override to try
the preview, keeping your app's committed dependency pin intact.

## Start with one screen

Keep your existing product and imports. `LubaCore` supplies the theme,
`LubaComponents` adds controls, and `LubaUI` includes both. Existing
`.accented` themes continue to work. A generated theme also changes type,
spacing, corners and status colors, so start on a small subtree.

```swift
import SwiftUI
import LubaUI

struct FieldSummary: View {
    var body: some View {
        LubaCard {
            LubaBadge("Saved", style: .success)
        }
        .lubaTheme(.brand(hex: 0x42654B, personality: .editorial, density: .compact))
    }
}
```

- **Color.** Use a 24-bit sRGB hex value for repeatable output across Swift,
  MCP and the playground. For a SwiftUI color use
  `.brand(accent: Color(hex: 0x42654B))`. The latter resolves light and dark
  separately and composites transparency over each stock surface. An
  unresolvable seed falls back to sage. watchOS uses the dark appearance.
- **Personality.** `.rounded` uses rounded type, `.minimal` uses system type,
  and `.editorial` uses serif titles. Each has a matching set of corner radii.
  Code stays monospaced.
- **Density.** Choose `.compact`, `.comfortable` or `.spacious`. This changes
  spacing independently of Dynamic Type and minimum touch targets.
- **Contrast.** Accent and status colors can move toward black or white.
  The generator targets at least 4.5 to 1 against their subtle wash and
  deepest stock surface, or 7 to 1 with increased contrast. Inspect the
  actual colors with `LubaBrandPalette(hex:dark:highContrast:)`. Check other
  combinations, gradients, images and custom overlays in the rendered app.

Read colors through `@LubaEnvironment` so environment changes reach your
views. Increase Contrast or `.lubaConfig { $0.highContrastMode = true }`
selects the alternate palette for a generated theme. When building a custom
theme, supply `highContrastColors` if you want an alternate palette.

## Check behavior during upgrade

1. **Filled controls.** Inspect the pressed state, switch thumb, destructive
   buttons and status badges in both appearances. A custom status fill
   derives its own foreground. Override a specific role with
   `colors.statusForegrounds(warning: .black)` after checking the pair.
   Read `textOnSuccess`, `textOnWarning`, `textOnError` or `textOnAccent`
   for text on filled backgrounds.
2. **Access and focus.** On iOS, call `LubaAnnounce.layoutChanged(_:)` from
   the main actor. In a background async operation, use
   `await MainActor.run { LubaAnnounce.layoutChanged() }` or resolve the
   target on the main actor. UIKit focus targets must stay on that actor.
3. **Layout.** Chips and segmented labels can wrap at accessibility sizes.
   Allow vertical growth and test your longest localized labels. Use
   native buttons for actions and keep an alternative to swipe gestures.
4. **Glass.** With Swift 6.2 and matching SDKs, iOS, macOS, tvOS and watchOS
   26+ use native glass. Group related controls with
   `.lubaGlassContainer()`. Earlier OS versions and visionOS use material
   where available. watchOS 9, Reduce Transparency and increased contrast
   use a solid surface. Review the [glass examples](../Sources/LubaUI/LubaUI.docc/GlassEffects.md).
5. **Other inputs.** Check remote focus and directional adjustment on tvOS.
   Menus on watchOS and earlier tvOS use a sheet. On watchOS and tvOS the
   text area uses a native field with platform-specific editing behavior.

## Compatibility and adoption

The package still declares iOS 16, macOS 13, tvOS 16, watchOS 9 and visionOS 1.
The project checks source compatibility against the 0.3.0 public API on
macOS and builds consumer packages for each product. Platform-specific
isolation, layout and behavior need separate checks. There is no binary
compatibility guarantee for this source package. Document any further
source changes here before tagging a release.

Try one of the [eight screen patterns](../Examples/Patterns) or connect
the [local MCP server](../mcp-server/README.md#current-checkout) with
Node.js 20+. Its source and contrast checks help locate issues. Confirm
focus order, text growth, contrast over real content and remote or keyboard
input in the app. Follow the [release checks](ReleasePlan.md) before
updating production pins. To roll back a trial, remove preview-only calls
and the local override, then restore the previous package resolution.

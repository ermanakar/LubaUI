# LubaUI in 40 seconds

[![Watch LubaUI in 40 seconds. The same SwiftUI screen in Sage and Ocean.](lubaui-cover.jpg)](lubaui.mp4?raw=true)

[Open the narrated MP4](lubaui.mp4?raw=true) · [Try the interactive demo](https://shopofluba.de/lubaui)

The video includes optional English captions. The transcript below pairs the
narration with what changes on screen.

## Transcript

**0:00 · Two themes**

LubaUI is a composable design system for SwiftUI. Shared foundations, with room for your identity.

*The same screen appears in Sage and Ocean. One phone switches to dark mode.*

**0:07 · Theme values**

One theme connects colors, typography, spacing, and shape. Change the theme, and every component follows.

*Selecting Ocean changes the button, progress bar, and toggle together. The
Swift example reads the accent color through `@LubaEnvironment`.*

**0:13 · Press and expand**

Press feedback and expansion compose with native views. A shared motion policy respects Reduce Motion.

*A tap reveals a detail card. The SwiftUI button uses
`LubaPressableButtonStyle` and `.lubaExpandable` together.*

**0:20 · Swift and MCP**

Use the core, or ready-made controls. Coding agents can query the same components and tokens through MCP.

*The [Swift package](https://swiftpackageindex.com/ermanakar/LubaUI) offers
`LubaCore`, `LubaComponents`, and `LubaUI`. The [MCP server](https://www.npmjs.com/package/lubaui-mcp/v/1.4.0)
returns `LubaSpacing.lg` as the first match for “card padding”, with a default of 16 pt.*

**0:27 · Wirkraum**

Already used in Wirkraum, a released, offline field tool for exploring Natura 2000 areas and their sources.

*The [Wirkraum](https://shopofluba.de/wirkraum-app) detail view switches from
species to habitats. These examples show its LubaUI 0.2.0 integration with
sample data. The standalone showcase uses LubaUI 0.3.0.*

**0:35 · Get LubaUI**

Build distinct products. Keep the foundations consistent. LubaUI.

*The closing screen lists LubaUI 0.3.0 on the Swift Package Index and
`lubaui-mcp@1.4.0` on npm.*

## Credits

- Made with [Brag](https://github.com/latent-spaces/brag) and rendered with [Hyperframes](https://github.com/heygen-com/hyperframes).
- Music by [Sascha Ende, ende.app](https://ende.app/en), *Happy Beats / Business Moves Vol. 11* ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)). The track was excerpted, faded, and mixed with narration.
- Sound effects by [Kenney](https://kenney.nl/) (CC0). English narration synthesized locally with Kokoro.
- [LubaUI showcase](README.md) and [Wirkraum](../in-use/README.md) captures from the iOS Simulator. The app imagery and soundtrack have separate terms from the Swift library's MIT license.

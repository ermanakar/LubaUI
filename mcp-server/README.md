# LubaUI MCP Server

The [LubaUI](https://github.com/ermanakar/LubaUI) Model Context Protocol server
helps an assistant build SwiftUI interfaces using the same themes, components
and example screens as the app. It runs locally over stdio.

| Swift library | MCP server | Tools |
| --- | --- | --- |
| 0.3.0 | 1.4.0 | Ten lookup, validation and migration tools. |
| 0.4.0 | 1.5.0 | All fifteen tools, including generated themes and eight screen examples. |
| 0.4.1 | 1.5.1 | Audited Swift examples and guidance for accessible hold alternatives. |

## Setup

### Install MCP 1.5.1 for LubaUI 0.4.1

With Node.js 20 or later and npm, register [lubaui-mcp 1.5.1](https://www.npmjs.com/package/lubaui-mcp/v/1.5.1)
in Claude Code with this command.

```bash
claude mcp add lubaui -- npx -y lubaui-mcp@1.5.1
```

In other stdio clients, use `npx` as the command and
`["-y", "lubaui-mcp@1.5.1"]` as the arguments.
Restart the client if needed. If your app still uses LubaUI 0.3.0, run
[`npx -y lubaui-mcp@1.4.0`](https://www.npmjs.com/package/lubaui-mcp/v/1.4.0) instead.

Try asking it to look up **card padding**. The first match is `LubaSpacing.lg`
(16 pt by default). In a themed SwiftUI view, read `luba.spacing.lg` to respect
the current theme.

### Current checkout

To test local changes, build this checkout with Node.js 20 or later. Give it a distinct name if you also have the published version registered.

```bash
cd /absolute/path/LubaUI/mcp-server
npm ci
npm run build
claude mcp add lubaui-local -- node /absolute/path/LubaUI/mcp-server/bin/lubaui-mcp.js
```

Replace the example path with your checkout path. Other MCP clients can use the same `node` command and absolute script path in their server configuration. This repository does not supply a project-level `.mcp.json`.

The older MCP 1.3.1 catalog targets the single-module library. Version 1.4.0
covers the three Swift products, retired chart APIs, Dynamic Type, theme
overrides and the 2 pt spacing token.

---

## Tools

### Build a screen with MCP 1.5

Try this prompt in your coding assistant after registering the server.

> Build a compact settings screen with an editorial theme seeded by #6750A4.
> Retrieve the LubaUI settings pattern and keep its reset confirmation.
> Apply the theme outside the screen, review the SwiftUI and check contrast
> for normal and pressed buttons in both appearances.

The following examples show the arguments the assistant can send. Each of the
five tools returns JSON as MCP text and structured content.

#### `generate_theme`

```json
{ "accent": "#6750A4", "personality": "editorial", "density": "compact" }
```

The result includes a Swift modifier, spacing and radius scales, type choices,
light and dark palettes, higher-contrast variants and unrounded contrast ratios.
The seed is a six-digit sRGB color. The palette adjusts each semantic fill for
readability, so the resulting color can differ from the seed.

- `personality` accepts `rounded` (default), `minimal` or `editorial`.
- `density` accepts `compact`, `comfortable` (default) or `spacious`.

```swift
SettingsPattern()
    .lubaTheme(.brand(hex: 0x6750A4, personality: .editorial, density: .compact))
```

#### `get_pattern`

```json
{ "id": "settings" }
```

Send `{}` to list the available screens. Supply an ID to retrieve the complete
Swift file with an Xcode preview and accessibility checks. The eight bundled
IDs are `authentication`, `settings`, `onboarding`, `search_results`,
`dashboard`, `detail`, `subscription` and `offline`. Authentication,
subscription and connectivity behavior are local demonstrations.

#### `suggest_composition`

```json
{ "description": "Settings with expandable preferences and swipe to archive" }
```

English keywords rank up to three relevant screens. Results include matching
terms, components, accessibility checks, arguments for `get_pattern` and
interaction examples. Supply up to 500 characters.

#### `audit_view`

```json
{ "source": "Text(\"Notes\").foregroundStyle(.red).padding(14).onTapGesture { open() }" }
```

Send SwiftUI text directly, up to 32,768 characters. The server scans in memory
and returns up to 50 line-numbered suggestions. It never opens a supplied path
or runs the source. Keep private data out of prompts and client logs.

Rules cover fixed spacing, corner radii, colors, typography, gestures, labels,
animation and common API mistakes. They inspect individual lines and can miss
multiline expressions or code inside string interpolation. A compiler and
device testing are still needed.

In this checkout, `hold-action` asks you to verify an equivalent visible button
for `.lubaLongPressable` and `.onLongPressGesture`. The heuristic recognizes a
single-line hold followed immediately by a labeled `Button` or `LubaButton`
calling the same no-argument handler. More complex layouts may need manual
review. Check focus, activation and the confirmation flow on the device.

#### `check_accessibility`

```json
{
  "pairs": [
    { "name": "Save", "foreground": "#FFFFFF", "background": "#6750A4" }
  ],
  "targets": [
    { "name": "Close", "width": 40, "height": 44, "label": "Close panel" }
  ],
  "minimumTouchTarget": 44
}
```

Supply one or both arrays, each containing up to 50 items. Provide actual
opaque six-digit sRGB colors after compositing translucent layers.
The tool compares unrounded ratios against the WCAG AA thresholds for
[normal text and large text](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)
and [meaningful non-text cues](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html).
Set `usage` to `text` (default, 4.5:1), `largeText` or `nonText` (both 3:1).

Measure the full tappable area in points. The configurable minimum defaults
to LubaUI’s 44 pt. Omit a label to flag it for verification, or pass an empty
string if it is missing. Verify spoken names, focus order, clipping, target
sizes and motion in the running app.


### Lookup Tools

#### `lookup_token`

Find a single design token by name or description.

```
lookup_token({ query: "card padding" })
→ First match: LubaSpacing.lg — 16 pt — "Large — card padding, section spacing, standard gap"
```

**Parameters:**
- `query` (required) — Token name, API path, or description
- `category` (optional) — Filter: `spacing`, `radius`, `color`, `typography`, `motion`, `glass`

#### `lookup_component`

Get the full API for a single component.

```
"How do I use LubaButton?"
→ Parameters, styles, sizes, code example, related tokens
```

**Parameters:**
- `query` (required) — Component name (fuzzy: "Button", "LubaTextField", "toast")

#### `lookup_primitive`

Look up a single interaction primitive.

```
"How do I add swipe-to-delete?"
→ .lubaSwipeable() modifier, parameters, 6 presets, code example
```

**Parameters:**
- `query` (required) — Primitive name (fuzzy: "pressable", "swipeable", "glass")

### Batch Tools

For looking up multiple items at once — use these instead of calling the single-lookup tools repeatedly.

#### `lookup_components`

Look up multiple components in a single call. Returns full specs for each match.

```
queries: ["Button", "Card", "TextField", "Tabs", "Badge"]
→ 5 components with parameters, code examples, tokens, and notes
```

**Parameters:**
- `queries` (required) — Array of component names

#### `lookup_tokens`

Look up multiple tokens in a single call.

```
queries: ["spacing large", "radius medium", "press scale", "accent"]
→ All matching tokens with values, tiers, and descriptions
```

**Parameters:**
- `queries` (required) — Array of token queries
- `category` (optional) — Filter all queries by category

### Validation Tools

#### `validate_spacing`

Check whether spacing matches the named scale. Most values use a 4pt grid; `LubaSpacing.xxs` is the explicit 2pt exception.

```
"Is 14pt valid?"
→ No — 14pt is NOT on the 4pt grid.
  Nearest: LubaSpacing.md (12pt) and LubaSpacing.lg (16pt)
```

**Parameters:**
- `value` (required) — Spacing value in points

#### `validate_radius`

Check if a corner radius is on the LubaRadius scale.

```
"Is 10pt a valid radius?"
→ No — nearest: LubaRadius.sm (8pt) and LubaRadius.md (12pt)
```

**Parameters:**
- `value` (required) — Radius value in points

### Recommendation Tools

#### `suggest_tokens`

Describe what you're building and get token, component, and primitive recommendations — with full specs including parameters and code examples.

```
"I'm building a notification banner"
→ Spacing, colors, radius, typography recommendations
  + full specs for LubaToast, LubaAlert, lubaGlass
```

**Parameters:**
- `description` (required) — What you're building ("settings page", "profile card", "loading state")

Recognizes these patterns: `form`, `notification`, `banner`, `card`, `list`, `loading`, `navigation`, `profile`, `modal`, `settings`.

#### `get_color_palette`

Browse colors by category or search across the palette.

```
"Show me the surface colors"
→ background (#FAFAFA/#0D0D0D), surface (#FFFFFF/#171717),
  surfaceSecondary (#F5F5F5/#212121), surfaceTertiary (#EFEFEF/#2A2A2A)
```

**Parameters:**
- `query` (required) — Category name (`greyscale`, `surfaces`, `accent`, `text`, `semantic`, `border`, `glass`) or search term

### Migration Tool

#### `plan_migration`

Generate a mapping from an existing design system to LubaUI. Provide your source tokens and get a complete migration table.

```
source_system: "Custom DS with violet accent"
colors: [{ name: "DS.Colors.accent", value: "#A78BFA" }]
spacing: [{ name: "DS.Spacing.md", value: 16 }]
components: [{ name: "HeroCard", description: "large card with shadow" }]

→ Color mappings (exact/nearest with hex values)
  Spacing mappings (exact/nearest with delta)
  Component mappings (LubaCard, with full specs and code examples)
```

**Parameters:**
- `source_system` (required) — Name or description of your current design system
- `colors` (optional) — Array of `{ name, value (hex), usage? }`
- `spacing` (optional) — Array of `{ name, value (pt) }`
- `radii` (optional) — Array of `{ name, value (pt) }`
- `typography` (optional) — Array of `{ name, size (pt), weight? }`
- `components` (optional) — Array of `{ name, description }`

---

## Resources

| URI | Contents |
| --- | --- |
| `lubaui://reference/full` | Architecture, authoring tools, patterns index, tokens, component and primitive APIs |
| `lubaui://components` | Components and primitives with parameters, examples and notes |
| `lubaui://tokens/all` | Default spacing, radius, colors, typography, motion and glass tokens |
| `lubaui://architecture` | Version and release status, package products, theme conventions and pattern IDs |

Use `get_pattern` to retrieve one screen at a time. This keeps full source files out of the reference response.

---

## Architecture

```
mcp-server/
├── package.json
├── tsconfig.json
└── src/
    ├── index.ts              # Server entry, tool/resource registration
    ├── data/
    │   ├── tokens.json       # Spacing, radius, colors, typography, motion, glass
    │   ├── components.json   # Component APIs with parameters and examples
    │   ├── primitives.json   # 7 primitives with modifiers and patterns
    │   └── patterns.json     # 8 generated screen examples
    ├── tools/
    │   ├── authoring.ts      # Registers the five authoring tools
    │   ├── brand.ts          # Palette calculations shared with the playground
    │   ├── theme.ts          # generate_theme
    │   ├── patterns.ts       # get_pattern and suggest_composition
    │   ├── audit.ts          # audit_view
    │   ├── accessibility.ts  # check_accessibility
    │   ├── lookup.ts         # lookup_token, lookup_component, lookup_primitive, get_color_palette
    │   │                     # + batch: lookup_components, lookup_tokens
    │   ├── validate.ts       # validate_spacing, validate_radius
    │   ├── suggest.ts        # suggest_tokens (returns full component specs)
    │   └── migrate.ts        # plan_migration (token + component mapping)
    └── utils/
        ├── paths.ts          # Data directory resolution (source + dist)
        └── search.ts         # Scored fuzzy search (camelCase-aware)
```

Tokens and component guidance are reviewed alongside Swift changes.
The pattern catalog is generated from the Swift examples. Tests exercise
the packed distribution and check the same brand fixtures as the Swift suite.

**Transport:** stdio via `@modelcontextprotocol/sdk`. The published package runs compiled JavaScript through `bin/lubaui-mcp.js`. Use `npm start` for source development.

---

## Updating Data

When tokens or components change in the Swift sources, update the corresponding JSON file in `src/data/`:

- **Token changes** (new spacing value, color tweak) → edit `tokens.json`
- **New component or API change** → edit `components.json`
- **New primitive or modifier change** → edit `primitives.json`

Edit screen examples under `Examples/Patterns` at the repository root, then
run `python3 Scripts/patterns.py` from the root to regenerate the catalog.
Keep fixture bindings and action placeholders in `tests/check-examples.mjs`
in sync with any new snippets.

---

## Development

```bash
# Install
cd mcp-server && npm ci

# Test manually (sends JSON-RPC over stdin)
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0.0"}}}' | npx tsx src/index.ts

# List tools
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0.0"}}}
{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}' | npx tsx src/index.ts

# Type check
npx tsc --noEmit

# Build, validate data, and exercise the packed MCP over stdio
npm test

# Run only the example audit in a Git checkout
npm run audit:examples

# Audit the lockfile
npm audit

# On macOS, build the root Swift package and typecheck all examples
swift build --package-path ..
npm run test:swift

# Inspect the release archive without publishing
npm pack --dry-run
```

`npm test` includes `npm run audit:examples`. This check calls the same
`audit_view` implementation as the server. It fails on findings in Swift
fences in Markdown, `llms.txt` and Swift source comments, all Swift files in
`Examples/`, static `CodeBlock` and `CopyableCode` examples in showcase screens,
catalog examples, screen patterns, composition recipes and every combination
of theme personality and density. It reports source locations and rules.

Run the audit in a full Git checkout. It includes new, unignored examples.
The showcase theme picker constructs its copyable code at runtime. That
specific call is reported separately. The intentionally flawed JSON request
in the `audit_view` section has its own test for the expected three findings.
These checks do not compile Swift snippets or exercise assistive technology.

For a custom Swift build directory set `LUBA_SWIFT_MODULES` to the directory
containing the three compiled `.swiftmodule` files. The check typechecks the
26 component snippets, seven primitive examples, three generated theme calls
and eight pattern sources against the built library.

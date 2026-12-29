# Changelog

All notable changes to LubaUI are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased] — 0.5.0

### Added

- `LubaNotice` keeps a summary visible while readers expand supporting details.
- `LubaEmptyState` pairs an explanation with optional recovery actions.
- `LubaCoverageIndicator` distinguishes a known total from a missing one. `LubaMetricGroup` lays out related values at different text sizes.
- `LubaSelectionSummary` names the selected fields in the reader's language and offers one clear action. The caller supplies the labels and owns the selection.

### Fixed

- Search prompts now use the theme's secondary text color. Metric rows distribute across the available width before stacking. Coverage tiles can use their own visible heading while retaining the accessibility label.
- A labeled `LubaToggle` exposes one native button with its state. The previous accessibility wrapper could expose a second button with the same label.

## [0.4.1] — 2026-12-22

### Fixed

- VoiceOver reads the editable field without stopping separately on its visible label or decorative icons. The clear action and validation text remain accessible.
- The showcase uses native buttons for card selection, expansion and configuration. Hold shortcuts have visible alternatives and both delete paths require confirmation.

### Added

- MCP 1.5.1 checks hold gestures for a matching button and ships revised Swift examples. The package tests run the same audit on the documentation, static showcase snippets and generated output.
- The showcase suite verifies VoiceOver speech on OS 27 simulators. Documentation-only changes can skip Apple builds while the Linux checks continue to run.

## [0.4.0] — 2026-12-21

### Added

- Generate adaptive palettes, typography, corners and spacing with
  `.lubaTheme(.brand(hex: 0x6750A4))`. The playground and MCP share the same color fixtures.
- Try eight interactive [screen patterns](Examples/Patterns) in the showcase.
  MCP 1.5 adds theme generation, patterns, composition guidance,
  source review and contrast and target checks.
- Add iOS visual regression fixtures, Swift 6 and public API checks, and
  tvOS, watchOS and visionOS simulator builds.

### Changed

- Use semantic foregrounds on filled controls, honor increased contrast,
  and improve text wrapping and target sizes at accessibility sizes.
- Use native glass on supported 26+ platforms with material and solid fallbacks.
  Adapt menus, text entry, sliders and swipe actions to available input methods.
- On iOS, call `LubaAnnounce.layoutChanged(_:)` on the main actor.
  See [Migrating to 0.4](docs/MigratingTo0.4.md) before upgrading.

## [0.3.0] — 2026-10-15

### Changed

- Split the package into independently selectable `LubaCore` and `LubaComponents` products. `LubaUI` re-exports both so existing non-chart imports continue to work.
- Remove chart wrappers, protocols, `.lubaChartStyle()`, chart tokens, and the chart showcase. Apps that used those APIs must migrate to native Swift Charts; no optional chart product is retained.
- Keep existing theme palette/grid/axis color values for source compatibility. No library target imports the Charts framework.
- Route component haptics through the nearest configuration, including impact intensity.
- Move localized resources into Core, shared by all products.

### Fixed

- Buttons with omitted `style:` and cards with omitted `elevation:` inherit the nearest `LubaConfig`. Explicit and custom styles retain precedence.
- Interactive chips use separate native selection/dismiss buttons and honor `minimumTouchTarget`; static chips remain compact.
- Text fields pad their native input vertically for larger type, honor configured minimum height, and give their clear action a full target and localized label.
- MCP validation and migration read their scales from the lookup catalog and accept `LubaSpacing.xxs` (2pt). Migration rejects malformed hex colors. The MCP 1.4.0 package describes LubaUI 0.3.0 and explains migration for retired chart queries.
- README, DocC, and agent guidance describe the released tag, theme dimension resolution, accessibility limits, and material-only glass behavior accurately.

### Documentation and validation

- Add real interface screenshots focused on component usage, with source/attribution notes and no app download promotion.
- Shorten the README and move detailed usage into `docs/Guide.md`.
- Add configuration and rendered-layout regressions, downstream import checks, a typechecked example, and MCP archive/stdio tests including malformed inputs, file traversal, and shell-like queries.
- Refresh compatible MCP dependencies; the dependency audit reports no known advisories.
- Remove personal demo names, embedded screenshot metadata, and the showcase signing team. Pin CI actions and limit workflow credentials to read-only repository access.


## [0.2.0] — 2026-08-10

The release that makes LubaUI's existing promises real. `.lubaTheme(…)` now
repaints components, Reduce Motion is honored system-wide, the type scale grows
with Dynamic Type, and built-in accessibility strings speak German as well as
English.

### Added

- **Functional theming.** `LubaThemeColors` grew from 7 properties into a full
  semantic role set — accent ramp, surface hierarchy (including an elevated
  surface), four text levels, borders/dividers/fills, four status colors with
  subtle variants, chart palette, and glass roles. Every public component now
  resolves its colors, fonts, **spacing, and radii** from the theme in the
  environment. Tier-3 component tokens keep their defaults and gain a resolver
  form — `LubaCardTokens.padding(luba.spacing)`,
  `LubaFieldTokens.cornerRadius(luba.radius)` — so a component still says
  "card padding" while the value follows the theme.
- **`@LubaEnvironment`** — one property wrapper giving a component the resolved
  `colors`, `fonts`, `spacing`, `radius`, `motion`, and `config` for its subtree.
  Works in `View`, `ViewModifier`, and `ButtonStyle`.
- **`LubaThemeColors.accented(_:)`** — derive a coherent accent ramp, focus
  border, informational color, and lead chart series from one brand color.
- **`LubaStatusRole`** and `colors.status(_:)` / `colors.statusSubtle(_:)` —
  a shared status vocabulary for alerts, toasts, and badges.
- **`.lubaTheme(colors:)`** — override just the palette for a subtree, keeping
  the inherited typography, spacing, and radii.
- **`LubaMotionPolicy`** — the single decision point for whether and how a view
  animates, combining `LubaConfig` with the system `accessibilityReduceMotion`
  value. Distinguishes essential, decorative, interaction, repeating,
  opacity-only, and information-carrying animation.
- **`LubaTextRole`** — 15 semantic type roles, each anchored to an Apple text
  style so the scale participates in Dynamic Type. `LubaFontSet` resolves them
  against the active theme and configuration.
- **`LubaStrings`** — built-in user-facing and accessibility strings, localized
  through `Bundle.module`. Ships English and German.
- **`LubaButtonStyleContext`** and context-based members on `LubaButtonStyling`,
  so custom button styles can follow the active theme.
- **`LubaSwipeActionColor`** — semantic color roles for swipe actions, letting
  the built-in presets follow the theme.
- iOS Simulator library build in CI, using a generic destination and the package
  scheme so it never depends on the showcase app or a named device.
- 57 new tests covering theme resolution, motion policy, typography,
  localization, and environment precedence (104 total). Two are structural
  guards: they fail if a theme color role is declared but never read by a
  component, or if component code reads the Tier-1 dimension scale directly
  instead of resolving through the theme.

### Changed

- **Type scale is now Dynamic Type-aware.** Roles resolve via
  `Font.system(_:design:weight:)` (system fonts) or
  `Font.custom(_:size:relativeTo:)` (custom families) instead of fixed point
  sizes. Three roles shift by 1–2pt at the default content size as a result:
  `title` 26 → 28, `subheadline` 14 → 15, `bodySmall` 14 → 15. Everything else
  keeps its size and now scales.
- **Component labels moved from fixed sizes onto roles**, so they scale too:
  text field labels and helper text, checkbox/radio/toggle/slider labels, slider
  values, badge text, divider labels, menu items, links, tooltips, tab labels,
  and sheet titles. Two shift by 1pt at the default content size: the tab label
  14 → 15, the sheet title 18 → 17.
- **`LubaTypography.custom(size:weight:design:relativeTo:)` is now explicitly the
  glyph-locked escape hatch.** It always honors the size passed to it, and
  `relativeTo:` now defaults to `nil`. It affects custom font families only —
  `Font.system(size:weight:design:)` is the only system-font API that takes an
  exact size, and it does not participate in Dynamic Type. Running text belongs
  on a `LubaTextRole`.
- `LubaThemeColors.divider`, `.glassBorder`, and `.glassShadow` are now read by
  `LubaDivider` and `.lubaGlass()`. They were declared and documented as
  themeable in earlier 0.2.0 development but nothing consumed them.
- **`LubaConfig` environment default is computed**, not stored. Mutating
  `LubaConfig.shared` now affects views that have no `.lubaConfig(…)` ancestor,
  instead of being frozen at first environment access.
- **`.lubaConfig { … }` inherits.** The closure receives the configuration from
  the enclosing subtree rather than a fresh copy of `LubaConfig.shared`, so
  nested calls compose.
- **`LubaSpinner` under Reduce Motion** stops rotating and breathes in opacity.
- **The tab selection indicator no longer slides under Reduce Motion.**
  `matchedGeometryEffect` animates position by construction, so it is skipped
  entirely in that mode and the indicator cross-fades in place instead.
- **Shimmer honors `animationSpeed`**, having previously animated directly
  rather than through the motion policy.
- **A dismissible chip's tap target fills the chip's height** rather than only
  the 16pt glyph circle. A 32pt chip cannot host a 44pt target without changing
  its proportions, so this takes it as far as the geometry allows.
- **Long-press progress rings keep their real duration** under Reduce Motion —
  the fill is the countdown, so shortening it would remove information.
- Controls that hold text use `minHeight` instead of a fixed height, so they
  grow with the type scale. Multi-word labels — button titles, toggle and
  checkbox labels, helper text — wrap. Compact tokens whose shape is the point
  — chips and segmented tab labels — stay on one line and truncate, because
  wrapping makes them outgrow their own silhouette.
- `LubaRating` stars, the `LubaAlert` dismiss button, and the `LubaSheet` close
  button now expand to the configured minimum touch target (44pt by default)
  while keeping their smaller visible glyphs.
- Built-in swipe action labels (`Delete`, `Archive`, `Pin`, `Unread`, `Flag`,
  `Share`) are localized.
- `LubaFieldState`, `LubaAlertStyle`, `LubaToastStyle`, and `LubaSparklineTrend`
  gained `…(_ colors:)` resolvers; their no-argument forms remain and use the
  default palette.
- Chart `color:` parameters became `Color?` (default `nil` → theme accent)
  instead of defaulting to `LubaColors.accent` at the call site.
- `LubaThemeTypography` init parameters became optional, so "not specified"
  is distinguishable from "specified as the default" and can fall through to the
  subtree's configuration. Its properties still read as non-optional `Font`.
- `LubaThemeColors` and `LubaThemeSpacing` inits gained trailing parameters with
  defaults; existing call sites are unaffected.
- CI now runs two jobs: SwiftPM build/test, and an iOS Simulator library build.

### Fixed

- **`LubaTypography.custom(size:)` discarded the requested size for system
  fonts**, resolving every call to the same text style. An 11pt badge and a 32pt
  avatar initial rendered identically, and a 9pt chip glyph overflowed its 16pt
  frame. The size is now always honored, and a regression test pins it.
- **Chips and segmented tabs broke at accessibility text sizes.** Found by
  running the components at AX5 rather than by reading the code: a chip's label
  overflowed its own capsule and the capsule rendered as a circle once the text
  wrapped, and segmented tab labels clipped mid-word. Both are compact tokens,
  so they now stay on one line and truncate, growing in height with the type
  scale. VoiceOver still reads the full label.
- **Spinners froze in a half-finished state when animations were switched off.**
  `LubaSpinner` chose its Reduce Motion fallback whenever motion was disallowed,
  including via `animationsEnabled = false` — where no animation exists to drive
  the fallback. The arc sat permanently at 50% opacity and the pulse ring at
  zero, i.e. invisible. Each style now settles on its resting state.

### Deprecated

- `LubaConfig.accentColorLight`, `LubaConfig.accentColorDark`, and
  `LubaConfig.setAccentColor(light:dark:)` — never read by components. Use
  `.lubaTheme(LubaThemeConfiguration(colors: .accented(color)))`.
- `LubaConfig.defaultCornerRadius` — never read by components. Use
  `LubaThemeRadius`.
- The fixed font-size component tokens superseded by text roles:
  `LubaFieldTokens.labelFontSize` / `.helperFontSize`,
  `LubaSelectionTokens.labelFontSize`, `LubaToggleTokens.labelFontSize`,
  `LubaSliderTokens.labelFontSize` / `.valueFontSize`,
  `LubaTabsTokens.fontSize` / `.underlineFontSize`,
  `LubaSheetTokens.titleFontSize`, and `LubaTooltipTokens.fontSize`. They are no
  longer what the components render, so reading them to match LubaUI's styling
  would now be misleading.
- `LubaReducedMotion.animation(_:)` and `LubaReducedMotion.safe` — they see only
  `LubaConfig.shared.animationsEnabled` and are blind to system Reduce Motion.
  Use `LubaMotionPolicy` via `@LubaEnvironment`.

### Migration

Existing code compiles unchanged; the showcase app builds against 0.2.0 with no
edits. Two things are worth doing deliberately:

1. **Adopt the theme.** Replace app-level accent overrides with
   `.lubaTheme(LubaThemeConfiguration(colors: .accented(brand)))`.
2. **Check text-heavy layouts once.** The three 1–2pt type changes are small, but
   Dynamic Type support means your layouts now genuinely grow. Test at
   `AX3`–`AX5` before shipping.

If you wrote a custom `LubaButtonStyling`, it keeps working — the new
context-based members default to forwarding to the ones you implemented.
Implement `foregroundColor(in:)`, `backgroundColor(in:)`, and `borderColor(in:)`
to make it theme-aware.

### Breaking changes

None intended. The one behavioral change that could surprise: mutating
`LubaConfig.shared` after views exist now takes effect where it previously did
not.

## [0.1.0] — Initial release

- Three-tier token system (primitives → semantic → component).
- 35+ components, 7 composable primitives.
- Environment-based `LubaConfig` and `LubaThemeConfiguration`.
- Glass/frosted primitive with material and solid fallbacks.
- Swift Charts wrappers with token-based styling.

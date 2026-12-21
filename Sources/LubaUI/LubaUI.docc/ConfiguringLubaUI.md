# Configuring LubaUI

Control colors, typography, motion, haptics, and accessibility through environment-based theming and configuration.

## Overview

LubaUI has two environment systems, and the split is deliberate:

- ``LubaThemeConfiguration`` decides how things **look** — colors, fonts, spacing, radii.
- ``LubaConfig`` decides how things **behave** — haptics, motion, accessibility, font family.

Components resolve colors, fonts, spacing, and radii from the theme. Tier-3
component tokens have resolver forms such as `LubaCardTokens.padding(luba.spacing)`.
Explicit component overrides take precedence over the theme.

Components read both through a single property wrapper, ``LubaEnvironment``, which
hands back a ``LubaContext`` with everything already resolved for the subtree.

### Reading the environment in a component

```swift
struct MyRow: View {
    @LubaEnvironment private var luba
    let isActive: Bool

    var body: some View {
        Text("Hello")
            .font(luba.fonts.body)
            .foregroundStyle(luba.colors.textPrimary)
            .padding(luba.spacing.md)
            .background(luba.colors.surface)
            .animation(luba.motion.animation(LubaMotion.stateAnimation), value: isActive)
    }
}
```

`@LubaEnvironment` works in any `DynamicProperty` host: `View`, `ViewModifier`,
and `ButtonStyle`.

> Important: Inside a component body, take colors from `luba.colors` and fonts
> from `luba.fonts` — never from the ``LubaColors`` or ``LubaTypography`` statics.
> The statics are the *authoring* source of truth and supply the theme's defaults;
> reading them directly is what stops `.lubaTheme(…)` from reaching the pixels.

### Generate a brand theme

The 0.4 preview accepts a 24-bit sRGB seed or a SwiftUI color. Install
the theme above the views that read it.

```swift
ContentView()
    .lubaTheme(.brand(hex: 0x6750A4, personality: .editorial, density: .compact))

SettingsView()
    .lubaTheme(.brand(accent: Color(hex: 0x2F5FD0), personality: .rounded, density: .comfortable))
```

Choose `.rounded`, `.minimal` or `.editorial` for typography and corner
radii. The editorial style uses a serif face for titles. All three preserve
monospaced code, Dynamic Type and the configured bold setting. Spacing
can be `.compact`, `.comfortable` or `.spacious`. Density leaves minimum
touch targets intact.

The generator evaluates each appearance independently. It adjusts foreground
roles toward black in light mode and white in dark mode to reach 4.5:1
against the corresponding subtle fill and the deepest stock surface.
The generated Increase Contrast variant targets 7:1 for those pairs.
Inspect resolved sRGB values with `LubaBrandPalette(hex:dark:highContrast:)`.
Composed controls, materials, custom surfaces and disabled states still
need testing in context.

### Theming

``LubaThemeColors`` is a full set of semantic roles. Every role defaults to the
matching ``LubaColors`` token, so the default theme is visually identical to the
unthemed system — including adaptive light/dark behavior, because the defaults
are themselves adaptive colors.

Derive a whole accent ramp from one brand color:

```swift
ContentView()
    .lubaTheme(LubaThemeConfiguration(colors: .accented(Color(hex: 0x2F5FD0))))
```

Or specify roles explicitly:

```swift
let theme = LubaThemeConfiguration(
    colors: LubaThemeColors(
        accent: LubaColors.adaptive(light: Color(hex: 0x2F5FD0), dark: Color(hex: 0x7FA8F5)),
        surface: LubaColors.adaptive(light: .white, dark: Color(hex: 0x15171C)),
        accentSubtle: LubaColors.adaptive(light: Color(hex: 0xEAF0FD), dark: Color(hex: 0x161C2B))
    ),
    radius: LubaThemeRadius(md: 14)
)

SettingsView().lubaTheme(theme)
```

Themes are hierarchical — a subtree inherits the nearest ancestor's theme. To
change only the palette and keep the inherited typography, spacing, and radii:

```swift
PromoBanner().lubaTheme(colors: .accented(.orange))
```

The `.accented` helper preserves the exact seed and chooses the label color
for its solid fill when `onAccent` is omitted. For custom accent colors, check
the result on every surface where the accent itself appears as text.

Solid status fills choose black or white labels in each appearance. A
custom palette can override those choices with
`colors.statusForegrounds(success:warning:error:)`. Check each custom
foreground against its fill, including pressed destructive controls.

The palette-only modifier replaces the entire inherited palette, including
its high-contrast variant. To use an alternate palette, supply
`highContrastColors` in `LubaThemeConfiguration`. The library's default
theme and generated themes already include one. Increase Contrast or
`highContrastMode` selects this palette through `luba.colors`.

#### Semantic roles

| Group | Roles |
|-------|-------|
| Brand | `accent`, `accentHover`, `accentSubtle`, `textOnAccent` |
| Surfaces | `background`, `surface`, `surfaceSecondary` (`surfaceElevated`), `surfaceTertiary`, `surfaceHover` |
| Text | `textPrimary`, `textSecondary`, `textTertiary`, `textDisabled` |
| Lines | `border`, `borderStrong`, `borderFocused`, `divider`, `fill` |
| Status | `success`, `warning`, `error`, `info` (+ each `…Subtle`), `textOnSuccess`, `textOnWarning`, `textOnError` |
| Custom chart colors (compatibility) | `chartPalette`, `chartGrid`, `chartAxisLabel` |
| Glass | `glassBorder`, `glassShadow` |

Use `background` and `surfaceTertiary` for page and nested surfaces in
your app. Chart helpers and legacy `primary` and `secondary` roles remain
available for existing custom themes.

Status roles are addressable programmatically via ``LubaStatusRole``:

```swift
luba.colors.status(.error)
luba.colors.statusSubtle(.warning)
luba.colors.chartColor(at: 3)     // wraps around the palette
```

### Configuration

```swift
ContentView().lubaConfig(.accessible)

ContentView()
    .lubaConfig { config in
        config.hapticsEnabled = true
        config.animationSpeed = 0.8
        config.highContrastMode = true
    }
```

The closure receives the configuration inherited from the enclosing subtree, so
nested calls compose rather than resetting to global defaults.

**Precedence:** the nearest `.lubaConfig(…)` ancestor wins. With no ancestor,
components fall back to `LubaConfig.shared`. Reads and replacements of this
value are synchronized. Set it at startup. Use environment configuration to
drive live changes within a screen and avoid competing read-modify-write
operations on the global fallback.

**Built-in presets:**

| Preset | Description |
|--------|-------------|
| `.minimal` | Haptics off, animations off |
| `.accessible` | Bold text, high contrast, 48pt touch targets |
| `.debug` | Debug outlines and accessibility logging |

#### Properties

**Haptics:**
- `hapticsEnabled` — Master haptic toggle
- `hapticIntensity` — Impact strength (0.0–1.0); subtree-aware through `luba.haptics` in 0.3.0. Selection and notification feedback use system-defined strength.

**Animations:**
- `animationsEnabled` — Master animation toggle
- `respectReducedMotion` — Honor the system Reduce Motion setting
- `animationSpeed` — Global speed multiplier

**Accessibility:**
- `highContrastMode` — Select the alternate palette when present and force solid glass fallbacks
- `useBoldText` — Bump every font weight one step
- `minimumTouchTarget` — Minimum interactive area (default: 44pt)

**Typography:**
- `useRoundedFont` — Use SF Rounded (default: true)
- `customFontFamily` — Override with a custom font family

> Deprecated: `accentColorLight`, `accentColorDark`, `setAccentColor(light:dark:)`,
> and `defaultCornerRadius` are superseded by the theme and were never read by
> components.

## Topics

### Reference

- ``LubaEnvironment``
- ``LubaContext``
- ``LubaConfig``
- ``LubaThemeConfiguration``
- ``LubaThemeColors``
- ``LubaStatusRole``
- ``LubaThemeTypography``
- ``LubaThemeSpacing``
- ``LubaThemeRadius``

## Release differences

In 0.2.0, `defaultButtonStyle` and `defaultCardElevation` are stored but ignored.
Version 0.3.0 reads the nearest configuration when `style:` or
`elevation:` is omitted. Explicit styles, custom button styling, and explicit
card elevations still win.

# LubaUI guide

[0.4.0 migration](MigratingTo0.4.md) · [Quick start](../README.md) · [API documentation](../Sources/LubaUI/LubaUI.docc/LubaUI.md)

## Press feedback and gesture shortcuts

### Give a card a primary action

Wrap the card in a native `Button` for keyboard and VoiceOver activation.
`LubaPressableButtonStyle` adds press feedback. Keep secondary controls
outside the label so each action gets its own focus target. The lower-level
`.lubaPressable()` gesture alone supplies no native button semantics.

```swift
Button(action: navigate) {
    LubaCard { Text("Open notes") }
}
.buttonStyle(LubaPressableButtonStyle(scale: LubaMotion.pressScaleProminent))
```

### Add swipe actions

Keep a visible control for people who use a keyboard or cannot swipe. For
destructive actions, disable full swipe and ask for confirmation in the same
handler for every input method.

```swift
VStack {
    Text("Field notes")
        .lubaSwipeable(trailing: [.archive { archive() }], allowsFullSwipe: false)
    Button("Archive") { archive() }
}
```

### Add a long press with progress

A hold can be an optional shortcut. Give the same action a visible button.
Here only the redundant hold hint is hidden from VoiceOver. Keep meaningful
content such as a document title accessible. A progress ring gives feedback
during the hold and does not replace confirmation. The same guidance applies
to the standalone `LubaLongPressButton`.

```swift
HStack {
    Text("Hold to archive")
        .accessibilityHidden(true)
        .lubaLongPressable(showProgress: true) { archive() }
    Button("Archive") { archive() }
}
```

### `.lubaShimmerable()` — Loading state for any view

```swift
// Shimmer anything while loading
Image("hero")
    .lubaShimmerable(isLoading: isLoading)
```

### `LubaExpandable` — Accordion behavior

```swift
LubaExpandable(isExpanded: $isOpen) {
    Text("FAQ Question")
} content: {
    Text("The answer goes here")
}
```

---

## Components

### Interactive Controls

| Component | What It Does |
|-----------|-------------|
| `LubaButton` | Primary, secondary, ghost, destructive, subtle. Loading states. Icons. |
| `LubaTextField` | Labels, icons, error states. Convenience: `.email()`, `.secure()` |
| `LubaTextArea` | Multi-line text editor with character counter and limits |
| `LubaSearchBar` | Search input with cancel button and submit handler |
| `LubaCheckbox` | Animated checkmark with label |
| `LubaRadio` | Radio button groups |
| `LubaToggle` | iOS-style toggle switch |
| `LubaSlider` | Value slider with optional labels |
| `LubaStepper` | Numeric +/- adjuster with configurable range and step |
| `LubaRating` | Star rating control with read-only display mode |
| `LubaTabs` | Segmented control with matched geometry animation |
| `LubaIconButton` | Icon buttons with 44pt touch targets |

### Layout & Containers

| Component | What It Does |
|-----------|-------------|
| `LubaCard` | Elevated container. Use as a native `Button` label for a primary action. |
| `LubaSheet` | Bottom sheets with size presets and drag indicator |
| `LubaDivider` | Horizontal/vertical dividers with optional labels |

### Feedback & Status

| Component | What It Does |
|-----------|-------------|
| `LubaToast` | Info, success, warning, error notifications with auto-dismiss |
| `LubaAlert` | Inline notification banner with semantic styles |
| `LubaNotice` | Persistent status summary with expandable details (0.5) |
| `LubaEmptyState` | Empty list or search with optional recovery controls (0.5) |
| `LubaCoverageIndicator` | Exact counts and a proportional bar for a known total (0.5) |
| `LubaProgressBar` | Linear progress indicator |
| `LubaCircularProgress` | Circular progress indicator |
| `LubaSpinner` | Arc, pulse, dots, and breathe loading styles |
| `LubaBadge` | Status badges with semantic colors |
| `LubaTooltip` | Contextual help popup with auto-dismiss |

### Data Display

| Component | What It Does |
|-----------|-------------|
| `LubaAvatar` | Image or initials with size variants |
| `LubaIcon` | Standardized icon sizing with semantic colors |
| `LubaCircledIcon` | Icons with circular backgrounds |
| `LubaSkeleton` | Shimmer loading placeholders (text, circle, card, row) |
| `LubaChip` | Dismissible filter/tag pill with selection state |
| `LubaSelectionSummary` | Selected values and a single clear action (0.5) |
| `LubaMetricGroup` | A short row of measures that stacks in limited space (0.5) |
| `LubaLink` | Inline text link with default, subtle, and external styles |
| `LubaMenu` | Context menu with icons and destructive item support |

Chart wrappers were removed in 0.3.0. For native Swift Charts, see the
[migration guide](MigratingTo0.3.md). The theme's chart color helpers remain for
existing custom themes and do not depend on the Charts framework.

### Summaries and recovery in 0.5

These examples use the local Swift package. The published 0.4.1 release
predates these components. Import `LubaUI` and supply localized strings for
titles, messages, actions and formatted metrics.

Keep the consequence visible when details are collapsed. A notice works
well when a user can continue with partial information. Use `LubaAlert`
for a short warning that needs no supporting detail.

```swift
struct LibraryStatus: View {
    @State private var expanded = false

    var body: some View {
        LubaNotice(
            "Some files are offline",
            summary: "Search covers only files on this device.",
            style: .warning,
            isExpanded: $expanded
        ) {
            LubaCoverageIndicator("Indexed files", count: 18, total: 24)
            LubaMetricGroup([
                .init("Photos", value: "12"),
                .init("Videos", value: "6"),
                .init("On disk", value: "42 MB", accessibilityValue: "42 megabytes")
            ])
        }
    }
}
```

The notice button announces its severity, summary and disclosure state.
Keep links inside the details. VoiceOver reads the exact count and optional
`detail` together. The count uses the view's number locale and the package's
English or German wording. A `nil` total preserves the known count. An empty
set shows zero of zero. Invalid ranges show the localized no-data label.
Only a valid positive total produces a bar. Metrics stack at accessibility
sizes or when the row would need to truncate.

Reuse the same reset action for a selection summary and an empty result.
Keep search and filter state in the containing screen.

```swift
struct FilterFeedback: View {
    let activeFilters: [String]
    let resultCount: Int
    let reset: () -> Void

    var body: some View {
        if resultCount == 0 && !activeFilters.isEmpty {
            LubaEmptyState(
                "No matches",
                message: "Clear filters to see all files.",
                systemImage: "magnifyingglass"
            ) {
                LubaButton("Clear filters", style: .secondary, action: reset)
            }
        } else if !activeFilters.isEmpty {
            LubaSelectionSummary(activeFilters, clearTitle: "Clear filters", onClear: reset)
        }
    }
}
```

For an empty collection, omit the action closure. Use existing
`LubaSearchBar`, `LubaChip` and `LubaIconButton` controls for input,
individual filters and map actions. In the showcase, try **Alert**,
**Progress**, **Empty States** and **Chips** with larger text.

---

## Design Tokens

Declare `@LubaEnvironment private var luba` in your view. Values shown below are defaults. A theme can override colors, spacing, typography and radii.

### Colors
```swift
luba.colors.textPrimary       // Main text
luba.colors.textSecondary     // Supporting text
luba.colors.accent            // Brand color (sage green)
luba.colors.success           // Positive states
luba.colors.warning           // Caution states
luba.colors.error             // Error states
luba.colors.surface           // Card backgrounds
luba.colors.background        // Page backgrounds
```

All colors are adaptive — they switch automatically between light and dark mode.

### Spacing (4pt base grid)
```swift
luba.spacing.xxs   // 2pt
luba.spacing.xs    // 4pt
luba.spacing.sm    // 8pt
luba.spacing.md    // 12pt
luba.spacing.lg    // 16pt
luba.spacing.xl    // 24pt
luba.spacing.xxl   // 32pt
luba.spacing.xxxl  // 48pt
luba.spacing.huge  // 64pt
```

### Motion
```swift
LubaMotion.pressScale        // 0.97 — the sweet spot
LubaMotion.pressAnimation    // Quick spring with bounce
LubaMotion.stateAnimation    // Smooth state transitions
LubaMotion.micro             // Ultra-quick feedback
LubaMotion.gentle            // Soft transitions
LubaMotion.disabledOpacity   // 0.45
```

### Typography
```swift
luba.fonts.largeTitle    // SF Rounded by default
luba.fonts.title
luba.fonts.headline
luba.fonts.body
luba.fonts.caption
// ... 15 roles total, every one Dynamic Type-aware
```

---

## Button Styles

```swift
LubaButton("Save", style: .primary) { }
LubaButton("Cancel", style: .secondary) { }
LubaButton("Delete", style: .destructive) { }
LubaButton("Learn More", style: .ghost) { }
LubaButton("Subtle", style: .subtle) { }

// With icon and loading state
LubaButton("Upload", style: .primary, isLoading: isUploading, icon: Image(systemName: "arrow.up")) {
    startUpload()
}

// Create your own style
struct BrandStyle: LubaButtonStyling {
    func foregroundColor(in context: LubaButtonStyleContext) -> Color {
        context.colors.textOnAccent
    }
    func backgroundColor(in context: LubaButtonStyleContext) -> Color {
        context.isPressed ? context.colors.accentHover : context.colors.accent
    }
    func foregroundColor(isPressed: Bool, colorScheme: ColorScheme) -> Color {
        foregroundColor(in: LubaButtonStyleContext(isPressed: isPressed, colorScheme: colorScheme))
    }
    func backgroundColor(isPressed: Bool, colorScheme: ColorScheme) -> Color {
        backgroundColor(in: LubaButtonStyleContext(isPressed: isPressed, colorScheme: colorScheme))
    }
    func borderColor(isPressed: Bool, colorScheme: ColorScheme) -> Color? { nil }
    var borderWidth: CGFloat { 0 }
    var defaultsToFullWidth: Bool { true }
    var haptic: LubaHapticStyle { .medium }
}

LubaButton("Custom", styling: BrandStyle()) { }
```

---

## Theming

`LubaColors` is the *authoring* source of truth. `LubaThemeColors` is the
*runtime* one. Every public component resolves its **colors and fonts** from the
theme in the environment — so applying a theme to a subtree actually repaints it.

Components also resolve spacing and radii through `luba.spacing` and
`luba.radius`. Component tokens express their role through resolver functions,
for example `LubaCardTokens.padding(luba.spacing)`. Explicit per-component
overrides take precedence over the theme.

```swift
@LubaEnvironment private var luba   // inside any View / ViewModifier / ButtonStyle

Text("Hello")
    .font(luba.fonts.body)
    .foregroundStyle(luba.colors.textPrimary)
    .background(luba.colors.surface)
```

### Applying a theme

In LubaUI 0.4, start with a color and choose how the interface feels.

```swift
ContentView()
    .lubaTheme(.brand(hex: 0x6750A4,
                      personality: .rounded, density: .comfortable))
```

Use `.brand(hex: 0x6750A4)` for the same sRGB seed in Swift, the playground
and MCP. Choose `.rounded`, `.minimal` or `.editorial` for typography and
corners. Choose `.compact`, `.comfortable` or `.spacious` for spacing.
Density preserves minimum touch targets. Generated colors adapt to light,
dark and Increase Contrast. The accent may shift to keep text readable.
See the [migration guide](MigratingTo0.4.md) for contrast targets and limits.

For an accent-only change, including in 0.3.0, use the existing color API.

```swift
ContentView()
    .lubaTheme(LubaThemeConfiguration(colors: .accented(.accentColor)))
```

`.accented(_:)` derives a coherent set from one brand color: the pressed accent,
the subtle wash, the focus border, the informational color, and the lead chart
series. Everything you do not name keeps LubaUI's defaults, so rebranding the
accent does not silently repaint your surfaces or text.

### A complete custom theme

Define the named colors below in your asset catalog, including light, dark
and high-contrast variants. Check each label against its fill, including
the pressed state. Use `.brand(hex:personality:density:)` to generate
a palette when you have only one seed color.

```swift
import SwiftUI
import LubaUI

extension LubaThemeConfiguration {
    static let studio = LubaThemeConfiguration(
        colors: LubaThemeColors(
            accent:           Color("StudioAccent"),
            background:       Color("StudioBackground"),
            surface:          Color("StudioSurface"),
            textPrimary:      Color("StudioText"),
            textSecondary:    Color("StudioSecondaryText"),
            accentHover:      Color("StudioPressed"),
            accentSubtle:     Color("StudioTint"),
            surfaceSecondary: Color("StudioSecondarySurface"),
            textOnAccent:     Color("StudioOnAccent"),
            border:           Color("StudioBorder"),
            chartPalette:     [Color("StudioAccent"), Color("StudioChartSecondary")]
        ),
        typography: LubaThemeTypography(
            // Anchor overrides to a text style so they keep scaling.
            title: .system(.title, design: .serif, weight: .bold),
            body:  .custom("Charter", size: 16, relativeTo: .callout)
        ),
        radius: LubaThemeRadius(md: 14, lg: 20)
    )
}

@main
struct StudioApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .lubaTheme(.studio)
        }
    }
}
```

Themes nest. A subtree can override just the palette and keep the inherited
typography, spacing, and radii:

```swift
PromoBanner()
    .lubaTheme(colors: .accented(.orange))
```

### Semantic roles

| Group | Roles |
|-------|-------|
| Brand | `accent`, `accentHover`, `accentSubtle`, `textOnAccent` |
| Surfaces | `background`, `surface`, `surfaceSecondary` (`surfaceElevated`), `surfaceTertiary`, `surfaceHover` |
| Text | `textPrimary`, `textSecondary`, `textTertiary`, `textDisabled` |
| Lines | `border`, `borderStrong`, `borderFocused`, `divider`, `fill` |
| Status | `success`, `warning`, `error`, `info` (+ each `…Subtle`) |
| Text on filled statuses (0.4 release) | `textOnSuccess`, `textOnWarning`, `textOnError` |
| Custom chart colors (compatibility) | `chartPalette`, `chartGrid`, `chartAxisLabel` |
| Glass | `glassBorder`, `glassShadow` |

Status roles are also addressable programmatically: `colors.status(.error)`,
`colors.statusSubtle(.warning)`, `colors.chartColor(at: 3)`.

---

## Configuration

Configuration is the *behavioral* half of the environment — haptics, motion,
accessibility, and font family. Theme handles looks; config handles conduct.

```swift
// Use a preset
ContentView().lubaConfig(.accessible)   // High contrast, bold text, larger touch targets
ContentView().lubaConfig(.minimal)      // No animations, no haptics
ContentView().lubaConfig(.debug)        // Debug outlines and a11y logging

// Customize inline — the closure receives the *inherited* configuration,
// so nested calls compose instead of resetting to the global defaults.
ContentView()
    .lubaConfig { config in
        config.hapticsEnabled = false
        config.highContrastMode = true
        config.useRoundedFont = false
    }
```

**Precedence:** the nearest `.lubaConfig(…)` ancestor wins. With no ancestor,
components fall back to `LubaConfig.shared`. Mutating `LubaConfig.shared` at any
point changes that fallback for views that have not been given their own value —
in 0.1.0 the fallback was frozen at first access.

### Available Settings

| Property | Default | Description |
|----------|---------|-------------|
| `hapticsEnabled` | `true` | Enable haptic feedback globally |
| `hapticIntensity` | `1.0` | Impact haptic intensity (0.0 - 1.0), resolved per subtree in 0.3.0 |
| `animationsEnabled` | `true` | Enable animations globally |
| `respectReducedMotion` | `true` | Honor the system Reduce Motion setting |
| `animationSpeed` | `1.0` | Animation duration multiplier |
| `minimumTouchTarget` | `44` | Minimum touch target size in points |
| `useBoldText` | `false` | Bold text for readability |
| `highContrastMode` | `false` | Increased contrast; forces solid glass fallbacks |
| `useRoundedFont` | `true` | SF Rounded (true) or SF Pro (false) |
| `customFontFamily` | `nil` | Custom font family override |
| `defaultButtonStyle` | `.primary` | Used by buttons with no explicit style (since 0.3.0; ignored in 0.2.0) |
| `defaultCardElevation` | `.low` | Used by cards with no explicit elevation (since 0.3.0; ignored in 0.2.0) |
| `showDebugOutlines` | `false` | Show component outlines for debugging |
| `logA11yWarnings` | `false` | Log accessibility warnings |

Deprecated in 0.2.0: `accentColorLight`, `accentColorDark`, `setAccentColor(light:dark:)`,
and `defaultCornerRadius`. They were never read by components; use the theme instead.

---

## Accessibility

### Reduce Motion

One policy decides whether anything moves, and every animated component routes
through it. It reads two inputs: `LubaConfig` (`animationsEnabled`,
`respectReducedMotion`, `animationSpeed`) and the system
`accessibilityReduceMotion` environment value.

| Situation | Behavior |
|-----------|----------|
| `animationsEnabled == false` | Nothing animates. State changes still apply, instantly. |
| Reduce Motion on, `respectReducedMotion == true` | Springs, press scale, slide/scale transitions, shimmer, and stagger are removed. Essential state changes become a short cross-fade. |
| Reduce Motion on, `respectReducedMotion == false` | Full motion — the app has explicitly opted out. |

Two things deliberately survive Reduce Motion, because removing them would
remove *meaning* rather than decoration:

- **Progress that fills over time** — the long-press progress ring keeps its
  real duration instead of snapping.
- **Opacity-only busy indicators** — `LubaSpinner` stops rotating and breathes in
  opacity instead, so "working…" is still legible without movement.

Custom components can use the same policy:

```swift
struct MyRow: View {
    @LubaEnvironment private var luba
    @State private var isOpen = false

    var body: some View {
        VStack {
            Button(isOpen ? "Hide details" : "Show details") {
                luba.motion.run(LubaMotion.stateAnimation) { isOpen.toggle() }
            }
            .buttonStyle(LubaPressableButtonStyle())
            if isOpen {
                Text("Details")
                    .transition(luba.motion.transition(.move(edge: .bottom)))
            }
        }
    }
}
```

| Policy method | Use for | Under Reduce Motion |
|---------------|---------|---------------------|
| `animation(_:)` | Essential state changes | Short cross-fade |
| `decorative(_:)` | Springs, bounce, press scale | `nil` |
| `interaction(_:)` | Press/hover color shifts | Short cross-fade |
| `repeating(_:)` | Shimmer, rotation | `nil` |
| `repeatingOpacity(_:)` | Opacity-only busy loops | Preserved |
| `continuous(_:)` | Progress that carries information | Preserved |
| `pressScale(_:)` / `motionAmount(_:)` | Transform amounts | Neutralized to 1.0 / 0 |
| `stagger(index:)` | List entrances | Delay collapses to 0 |

Haptics stay separately configurable via `hapticsEnabled` — a user who dislikes
animation may still want tactile confirmation.

### Dynamic Type

Every type role is anchored to an Apple text style, so the whole scale grows
with the user's setting:

```swift
luba.fonts.body              // scales from .callout
luba.fonts.title             // theme + config aware
luba.fonts(.caption)         // any role, resolved for the subtree
```

Custom font families use `Font.custom(_:size:relativeTo:)`, which keeps the
authored point size at the default content size and still scales.

`LubaTypography.custom(size:weight:)` is the escape hatch for **glyph-locked**
decoration — an SF Symbol in a fixed frame, initials sized from an avatar's
diameter. It honors the size you pass and does not scale, because
`Font.system(size:)` cannot be both exactly sized and Dynamic Type-aware. Use a
role for anything that is running text.

Controls that contain text (`LubaChip`, `LubaSearchBar`, `LubaTabs`, buttons)
use `minHeight` rather than a fixed height, so they grow with the type scale.
In 0.4, chips and segmented tab labels wrap at accessibility text
sizes. At smaller sizes they keep one line and expose the full text to
VoiceOver. Use at least 44pt targets for touch interfaces and verify the composed screen
with VoiceOver and large text. Version 0.3.0 makes chip selection, chip
dismissal, and text-field clearing honor the configured minimum; 0.2.0 has
smaller targets for those affordances.

### Localized strings

LubaUI ships its own accessibility and UI strings in **English and German**,
resolved through `Bundle.module`. A German app gets German VoiceOver output from
LubaUI's own controls without doing anything:

```swift
LubaButton("Speichern", isLoading: true) { }   // a11y value: "Wird geladen"
LubaSwipeAction.delete { }.label               // "Löschen"
LubaStrings.close                              // "Schließen"
```

Caller-provided labels always win — nothing built in overrides an explicit
`label:` or `.accessibilityLabel(…)`.

Adding a language: drop `<lang>.lproj/Localizable.strings` into
`Sources/LubaCore/Resources/` with the same keys as `en.lproj`. A test enforces key
parity between the shipped languages.

---

## Glass Effects

LubaUI includes a glass/frosted primitive that works across iOS versions:

```swift
// Apply glass to any view
VStack {
    Text("Frosted Content")
}
.padding(luba.spacing.lg)
.lubaGlass(.regular, tint: luba.colors.accent)

// Three intensity levels
.lubaGlass(.subtle)      // Light frosting — toolbars, FABs
.lubaGlass(.regular)     // Standard — cards, tab bars
.lubaGlass(.prominent)   // Heavy — panels, modals

// Built into components
LubaButton("Action", style: .glass) { }
LubaCard(style: .glass) { content }
LubaToast("Saved", style: .success, useGlass: true)
```

The 0.4 release uses native Liquid Glass on iOS, macOS, tvOS and watchOS 26+
with Swift 6.2 and a matching SDK. Group adjacent effects with
`.lubaGlassContainer()`. Earlier systems and visionOS use materials where
available. watchOS 9, Reduce Transparency and increased contrast use solid
surfaces. See [Glass Effects](../Sources/LubaUI/LubaUI.docc/GlassEffects.md).

---

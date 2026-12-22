# Color System

Adaptive colors that work across light mode, dark mode, and accessibility settings.

## Overview

LubaUI resolves semantic roles for the current appearance. watchOS uses the dark palette. Custom colors can be adaptive or fixed.

### Adaptive Colors

Declare `@LubaEnvironment private var luba` in your view to inherit the active
theme. Default colors adapt to appearance using platform-specific trait
resolution (`UIColor` on iOS, `NSColor` on macOS).

```swift
// Use semantic names — they adapt automatically
Text("Hello")
    .foregroundStyle(luba.colors.textPrimary)
    .background(luba.colors.surface)
```

### Surface Hierarchy

Surfaces layer from background to foreground:

| Token | Purpose |
|-------|---------|
| `LubaColors.background` | App-level background |
| `LubaColors.surface` | Cards, sheets, elevated content |
| `LubaColors.surfaceSecondary` | Nested surfaces, input fields |
| `LubaColors.surfaceTertiary` | Deeply nested or hover states |

### Greyscale

The default palette has eight adaptive grey steps from `gray900` to `gray50`, plus black and white. These values illustrate the appearance changes.

| Default token | Light | Dark |
| --- | --- | --- |
| `LubaColors.gray900` | `0x1A1A1A` | `0xF5F5F5` |
| `LubaColors.gray600` | `0x525252` | `0xB3B3B3` |
| `LubaColors.gray100` | `0xF5F5F5` | `0x1C1C1C` |

### Accent Color

The default sage fill pairs with `textOnAccent` in light and dark mode.

```swift
luba.colors.accent       // 0x5F7360 (light) / 0x9AB897 (dark)
luba.colors.accentHover  // Slightly shifted for hover states
luba.colors.accentSubtle // Low-opacity tint for backgrounds
```

### Semantic Colors

Status colors for feedback components:

```swift
luba.colors.success  // Green — positive outcomes
luba.colors.warning  // Amber — caution states
luba.colors.error    // Red — errors and destructive actions
```

### Text Colors

A three-level text hierarchy:

```swift
luba.colors.textPrimary    // Body text, headings
luba.colors.textSecondary  // Supporting text, labels
luba.colors.textTertiary   // Placeholder text and hints
luba.colors.textOnAccent   // Text placed on accent backgrounds
luba.colors.textOnSuccess  // Labels on the success fill
luba.colors.textOnWarning  // Labels on the warning fill
luba.colors.textOnError    // Labels on the error fill
```

### Custom Colors

Define a named color in your asset catalog with light and dark variants.
You can also pair two colors in code using `LubaColors.adaptive(light:dark:)`.

```swift
let brandBlue = Color("BrandBlue")
```

## Topics

### Reference

- ``LubaColors``
- ``LubaPrimitives``

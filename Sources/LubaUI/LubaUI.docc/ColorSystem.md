# Color System

Adaptive colors that work across light mode, dark mode, and accessibility settings.

## Overview

LubaUI resolves semantic roles for the current appearance. watchOS uses the dark palette. Custom colors can be adaptive or fixed.

### Adaptive Colors

All semantic colors use `LubaColors.adaptive(light:dark:)` under the hood, which maps to platform-specific trait resolution (`UIColor` on iOS, `NSColor` on macOS):

```swift
// Use semantic names — they adapt automatically
Text("Hello")
    .foregroundStyle(LubaColors.textPrimary)
    .background(LubaColors.surface)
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

A 10-step greyscale from `gray900` (near-black) to `gray50` (near-white), with `black` and `white` at the extremes. Each step is adaptive:

```swift
LubaColors.gray900  // 0x1A1A1A (light) / 0xF5F5F5 (dark)
LubaColors.gray600  // 0x525252 (light) / 0xB3B3B3 (dark)
LubaColors.gray100  // 0xF5F5F5 (light) / 0x1C1C1C (dark)
```

### Accent Color

The default sage fill pairs with `textOnAccent` in light and dark mode.

```swift
LubaColors.accent       // 0x5F7360 (light) / 0x9AB897 (dark)
LubaColors.accentHover  // Slightly shifted for hover states
LubaColors.accentSubtle // Low-opacity tint for backgrounds
```

### Semantic Colors

Status colors for feedback components:

```swift
LubaColors.success  // Green — positive outcomes
LubaColors.warning  // Amber — caution states
LubaColors.error    // Red — errors and destructive actions
```

### Text Colors

A three-level text hierarchy:

```swift
LubaColors.textPrimary    // Body text, headings
LubaColors.textSecondary  // Supporting text, labels
LubaColors.textTertiary   // Placeholder text and hints
LubaColors.textOnAccent   // Text placed on accent backgrounds
LubaColors.textOnSuccess  // Labels on the success fill
LubaColors.textOnWarning  // Labels on the warning fill
LubaColors.textOnError    // Labels on the error fill
```

### Custom Colors

Create your own adaptive colors:

```swift
let brandBlue = LubaColors.adaptive(
    light: Color(hex: 0x2563EB),
    dark: Color(hex: 0x60A5FA)
)
```

## Topics

### Reference

- ``LubaColors``
- ``LubaPrimitives``

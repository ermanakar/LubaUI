# Glass Effects

Apply native Liquid Glass or a platform fallback to a control or surface.

## Overview

With Swift 6.2 or newer and the matching SDK, `.lubaGlass()` uses
native Liquid Glass on iOS, macOS, watchOS and tvOS 26 or newer.
Older systems and visionOS use SwiftUI materials where available.
watchOS 9 uses an opaque surface. Pass `isInteractive: true` to
enable interaction on native glass when decorative motion is allowed.

### Basic Usage

Apply glass to any view:

```swift
Text("Floating label")
    .padding(luba.spacing.md)
    .lubaGlass(.subtle)
```

### Intensity Levels

On native glass, `.subtle` selects clear glass, `.regular` selects
regular glass, and `.prominent` adds a surface tint unless you supply
a custom tint. Material fallbacks use three different blur intensities.

| Style | Use Case |
|-------|----------|
| `.subtle` | Toolbars, floating action buttons |
| `.regular` | Cards, tab bars, sheet headers |
| `.prominent` | Modal backgrounds, large panels |

```swift
// Navigation overlay
toolbar.lubaGlass(.subtle)

// Floating card
card.lubaGlass(.regular, cornerRadius: luba.radius.lg)

// Full-screen overlay
panel.lubaGlass(.prominent)
```

### Color Tinting

Add a color tint over the glass surface:

```swift
LubaToast("Saved", style: .success, useGlass: true)
// Internally applies: .lubaGlass(.regular, tint: successColor)
```

### Components with Glass

Several components have built-in glass support:

```swift
// Glass button
LubaButton("Action", style: .glass) { }

// Glass card
LubaCard(style: .glass) { content }

// Glass tab bar
LubaTabs(selection: $tab, tabs: items, useGlass: true)

// Glass sheet header
LubaSheetHeader("Title", useGlass: true) { dismiss() }

// Glass toast
LubaToast("Message", useGlass: true)
```

### Accessibility Fallbacks

Reduce Transparency, Increase Contrast or `LubaConfig.highContrastMode`
select a solid surface with a border. Supply an opaque `surface` in custom
themes and check your foreground colors against the resulting background.

### Glass Containers

`.lubaGlassContainer()` groups nearby native glass effects for shared
compositing. Material and solid fallbacks preserve the original layout.

```swift
HStack {
    LubaButton("Add", style: .glass) { }
    LubaButton("Edit", style: .glass) { }
}
.lubaGlassContainer()
```

## Topics

### Reference

- ``LubaGlassModifier``
- ``LubaGlassStyle``
- ``LubaGlassTokens``

# Customizing Button Styles

Create custom button appearances using the LubaButtonStyling protocol.

## Overview

LubaUI buttons support both built-in style presets and fully custom styles through the `LubaButtonStyling` protocol. Use the enum for convenience, or implement the protocol for complete control.

### Built-in Styles

Six styles are included out of the box:

```swift
LubaButton("Save", style: .primary) { }      // Filled accent
LubaButton("Cancel", style: .secondary) { }   // Bordered
LubaButton("More", style: .ghost) { }         // Text only
LubaButton("Delete", style: .destructive) { } // Red, danger
LubaButton("Skip", style: .subtle) { }        // Minimal
LubaButton("Overlay", style: .glass) { }      // Frosted glass
```

### Creating a Custom Style

Override the context methods to use the active theme, including the pressed fill and its matching label color. The required legacy methods below forward to the same logic with the default palette.

```swift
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
```

Pass custom styles through `styling:`.

```swift
LubaButton("Continue", styling: BrandStyle()) { }
```

### Protocol Requirements

| Property/Method | Purpose |
|-----------------|---------|
| `foregroundColor(in:)` | Theme-aware text and icon color |
| `backgroundColor(in:)` | Theme-aware fill color |
| `borderColor(in:)` | Theme-aware border stroke color |
| `foregroundColor(isPressed:colorScheme:)` | Text and icon color |
| `backgroundColor(isPressed:colorScheme:)` | Fill color |
| `borderColor(isPressed:colorScheme:)` | Border stroke color |
| `borderWidth` | Border stroke width (0 for none) |
| `defaultsToFullWidth` | Whether the button expands to fill available width |
| `haptic` | Haptic feedback style on tap |

### Press State

LubaButton uses `LubaInteractiveButtonStyle` internally, which propagates press state via a `PreferenceKey`. Your custom style receives `isPressed: true` during the press gesture, letting you animate color changes.

## Topics

### Reference

- ``LubaButtonStyling``
- ``LubaButton``
- ``LubaButtonStyle``
- ``LubaPressableButtonStyle``
- ``LubaInteractiveButtonStyle``

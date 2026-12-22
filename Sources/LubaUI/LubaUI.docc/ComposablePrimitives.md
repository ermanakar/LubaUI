# Composable Primitives

Extract interactive behaviors into reusable modifiers instead of subclassing.

## Overview

LubaUI's core design philosophy is **composability over inheritance**. Rather than building a `TappableCard` subclass or a `SwipeableRow` wrapper, behaviors are extracted into *primitives* — SwiftUI view modifiers that can be applied to any view.

### The Seven Primitives

| Primitive | Modifier | Purpose |
|-----------|----------|---------|
| Pressable | `.lubaPressable()` | Scale animation, haptics, and tap handling |
| Expandable | `.lubaExpandable()` | Expand/collapse with smooth animation |
| Swipeable | `.lubaSwipeable()` | Swipe-to-reveal actions |
| Shimmerable | `.lubaShimmerable()` | Loading shimmer overlay |
| Long Pressable | `.lubaLongPressable()` | Long press with progress feedback |
| Glass | `.lubaGlass()` | Frosted glass/blur effect |
| Button Styling | `LubaButtonStyling` | Protocol for custom button appearances |

### Give a card one primary action

Wrap the card in a native `Button` to preserve keyboard and VoiceOver
activation. `LubaPressableButtonStyle` adds scale feedback. Keep secondary
actions outside the button label so they remain independently focusable.
The gesture modifier `.lubaPressable()` alone supplies no native button semantics.

```swift
Button(action: navigate) {
    LubaCard { Text("Open notes") }
}
.buttonStyle(LubaPressableButtonStyle(scale: LubaMotion.pressScaleProminent))
```

### Offer a hold as a shortcut

Keep a visible button for anyone who cannot hold. Route both actions through
the same handler, including any confirmation dialog. Only the redundant
hint is hidden from VoiceOver. Pair `LubaLongPressButton` with the same
visible alternative.

```swift
HStack {
    Text("Hold to archive")
        .accessibilityHidden(true)
        .lubaLongPressable(showProgress: true) { archive() }
    Button("Archive") { archive() }
}
```

### Add swipe actions

Pair swipe actions with visible controls. Disable full swipe for destructive
operations and require confirmation.

```swift
VStack {
    Text("Field notes")
        .lubaSwipeable(trailing: [.archive { archive() }], allowsFullSwipe: false)
    Button("Archive") { archive() }
}
```

### Shimmer Loading

Show a loading state over real content, or combine with redaction for full placeholder loading:

```swift
// Shimmer over visible content
ProfileCard(user: user)
    .lubaShimmerable(isLoading: isLoading)

// Shimmer with content redaction
ProfileCard(user: user)
    .lubaRedactedShimmer(isLoading: isLoading)
```

### Composing Primitives

Use a button to reveal more information. Keep its label in sync with the
expansion state.

```swift
Button(showDetails ? "Hide details" : "Show details") {
    showDetails.toggle()
}
.buttonStyle(LubaPressableButtonStyle())
.lubaExpandable(isExpanded: $showDetails) {
    DetailContent(item: item)
}
```

## Topics

### Primitive Reference

- ``LubaPressableModifier``
- ``LubaExpandable``
- ``LubaSwipeableModifier``
- ``LubaShimmerableModifier``
- ``LubaLongPressableModifier``
- ``LubaGlassModifier``
- ``LubaButtonStyling``
- ``LubaHapticStyle``

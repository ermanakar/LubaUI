# Motion and Animation

Two complementary systems for animation constants and applied animations.

## Overview

LubaUI splits motion into two enums that serve different purposes. Understanding when to use each one prevents confusion and keeps animation code clean.

### LubaMotion — Raw Constants

`LubaMotion` provides raw animation **values** — scale factors, durations, opacities, and spring configurations. Use these when you need values for `scaleEffect()`, `opacity()`, or custom animation logic.

```swift
// Scale feedback on press
.scaleEffect(luba.motion.pressScale(isPressed ? LubaMotion.pressScale : 1.0))

// Opacity for loading states
.opacity(isLoading ? LubaMotion.loadingContentOpacity : 1.0)

// Staggered animation delays
.animation(luba.motion.stagger(index: index), value: isVisible)
```

**Press scale hierarchy:** Smaller elements need more exaggerated scale change to feel responsive, while larger elements need less to avoid looking jarring:

| Constant | Value | Use Case |
|----------|-------|----------|
| `pressScaleCompact` | 0.95 | Small icons, badges |
| `pressScale` | 0.97 | Standard buttons, cards |
| `pressScaleProminent` | 0.98 | Large surfaces, hero cards |

### LubaAnimations — Applied Animations

`LubaAnimations` provides `Animation` objects and `AnyTransition` values. Resolve these through `luba.motion` to respect Reduce Motion and the app configuration. Declare `@LubaEnvironment private var luba` in your view.

**Spring presets:**

```swift
luba.motion.run(LubaAnimations.quick) { isExpanded.toggle() }
luba.motion.runDecorative(LubaAnimations.bouncy) { showConfetti = true }
```

| Preset | Feel |
|--------|------|
| `.quick` | Snappy, responsive |
| `.standard` | Balanced, natural |
| `.gentle` | Soft, relaxed |
| `.bouncy` | Playful, springy |

**Eased presets:**

| Preset | Feel |
|--------|------|
| `.fadeIn` | Smooth opacity entrance |
| `.smooth` | General-purpose ease |
| `.subtle` | Barely perceptible |

**Transitions:**

```swift
content.transition(luba.motion.transition(.lubaSlideUp))
content.transition(luba.motion.transition(.lubaScale))
content.transition(luba.motion.transition(.lubaFade))
```

**View modifier:**

```swift
view.animation(luba.motion.decorative(LubaAnimations.bouncy), value: isActive)
```

### When to Use Which

| Need | Use |
|------|-----|
| A value for `.scaleEffect()` | `LubaMotion.pressScale` |
| A value for `.opacity()` | `LubaMotion.loadingContentOpacity` |
| A state change | `luba.motion.run(LubaAnimations.quick) { … }` |
| A transition | `luba.motion.transition(.lubaSlideUp)` |
| A staggered animation | `luba.motion.stagger(index:)` |

### Respecting Reduced Motion

Do not gate animations by hand. ``LubaMotionPolicy`` is the single decision point,
and it sees both `LubaConfig` *and* the system `accessibilityReduceMotion` value:

```swift
@LubaEnvironment private var luba

// Essential state change — cross-fades under Reduce Motion, off when disabled.
luba.motion.run(LubaAnimations.standard) { isVisible.toggle() }

// Decorative motion — removed entirely under Reduce Motion.
view.animation(luba.motion.decorative(LubaMotion.pressAnimation), value: isPressed)

// Transform amounts, neutralized rather than animated away.
view.scaleEffect(luba.motion.pressScale(isPressed ? LubaMotion.pressScale : 1))
```

See <doc:AccessibilityAndMotion> for the full method-by-method table, including
the two cases that deliberately survive Reduce Motion: progress that carries
information, and opacity-only busy indicators.

## Topics

### Reference

- ``LubaMotion``
- ``LubaAnimations``
- ``LubaMotionPolicy``
- <doc:AccessibilityAndMotion>

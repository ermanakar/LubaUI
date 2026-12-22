# LubaUI showcase

An interactive catalog and set of compositions for LubaUI 0.4.1. The Xcode
project references the package in the repository root and deliberately keeps
`import LubaUI`, exercising the convenience umbrella after the module split.

Open `LubaUIShowcase.xcodeproj`, select the LubaUIShowcase scheme, and choose
an iPhone or iPad simulator. To try the app on hardware, check that the device
is available in Xcode's Device Hub, select your development team locally under
Signing & Capabilities, and choose the device as your run destination.
Keep personal signing settings out of version control.

- **Foundation → Package Products** explains Core, Components, and the umbrella.
- **Foundation → Theme** applies a full theme above a child that reads
  `@LubaEnvironment`. Change the palette to see controls and custom content agree.
- **Patterns** includes eight [complete screens](../Examples/Patterns).
  Try completing a task in Dashboard or switching modes in Authentication.
- **Patterns → Form Patterns** contains an in-memory form. Save, clear its name,
  and inspect the inline error. No account or network connection is involved.
- **Primitives → Composability** starts with a native button using
  `LubaPressableButtonStyle`, then adds expandable detail. Lower-level gesture
  examples still require app-specific keyboard and VoiceOver consideration.
- The home-screen leaf/moon button changes the appearance.

## Accessibility checks

Choose **Primitives → Pressable** for selection, **Long Pressable** for hold
cancellation and confirmation, and **Composability** for expansion. Explore
**Components → Cards**, **Foundation → Configuration** and **Patterns → Settings**
with larger text, a keyboard and VoiceOver.

From the package root, run `bash Scripts/check-showcase.sh "$SIMULATOR_UDID"`
on an iPhone or iPad simulator with OS 17 or later. On Xcode 27 with an
OS 27 simulator, the suite also verifies VoiceOver speech and focus order.
The UI tests have a separate deployment target from the iOS 16 app. Follow the [physical review](../docs/AccessibilityQA.md)
before a Swift release.

## Repeatable captures

Debug builds accept these launch arguments in the Xcode scheme:

```text
-showcase-screen Theme -showcase-light
-showcase-screen Theme -showcase-dark
-showcase-screen Dashboard -showcase-dark
-showcase-screen "Form Patterns" -showcase-light
-showcase-screen Buttons -showcase-light
-showcase-screen Composability -showcase-light
```

The screen value must match a catalog title. In Theme, select Ocean for the
custom-palette capture. In Composability, activate the first card to expand it.
Back returns to the catalog; launch arguments are applied only once per launch.
Release builds ignore these arguments.

Use the simulator's screenshot export at native resolution. Remove embedded
metadata without altering pixels, review every image for private content, and
keep [capture notes](../assets/showcase/README.md) alongside published images.

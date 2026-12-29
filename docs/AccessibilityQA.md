# Accessibility review for a Swift release

Start with the iPhone and iPad simulators in Device Hub. They exercise the
accessibility tree and touch interactions without interrupting a paired device.
Xcode 27 with an iOS 27 simulator also checks [VoiceOver speech](https://developer.apple.com/documentation/xcuiautomation/xcuivoiceoverservice)
and focus order for selection and hold alternatives. On earlier runtimes,
only the interaction and accessibility audit tests run. Finish the Swift
release review on hardware for tactile feedback, physical input and usability.

## Prepare the candidate

Use a clean checkout and keep the private review file on the same machine.
Choose an iPhone or iPad simulator running OS 17 or later. Run the showcase
command once per simulator. Use a fresh English-language OS 27 simulator
for speech. The tests temporarily enable its VoiceOver service and restore
the prior setting. They never enable VoiceOver on a paired device.

```bash
xcrun simctl list devices available
bash Scripts/check-showcase.sh "$SIMULATOR_UDID"
python3 Scripts/check-release-accessibility.py --init
```

Open `LubaUIShowcase/LubaUIShowcase.xcodeproj` and run the shared
**LubaUIShowcase** scheme from this checkout on each device. Use a development
signing team and a separate test bundle identifier. Keep local signing
overrides out of source control. Use the same candidate for both devices.

## Hands-on pass

Record what actually happened on **each** device in
`.local/release/accessibility.json`. Include reviewer initials, date, model
and OS version. Set `physical` to true only after using that device. For each
check, describe the observation in `observed` and set `passed` to true only
when it works. Keep failed observations for investigation. Leave untested
items false. Omit serial numbers, account names and personal data.

| Check | Exercise | Expected result |
| --- | --- | --- |
| VoiceOver | In **Primitives → Pressable**, select Favorite and two different cards. Visit **Composability**, then **Patterns → Settings**. Clear and retype the project name. | The rotor finds headings. Buttons speak their names and selection or expansion state. Only the current card is selected. The field, clear action and error are understandable, focus stays usable and decorative symbols add no stops. |
| Keyboard | Attach a hardware keyboard. Enable Full Keyboard Access. Use Tab, Shift-Tab and Space on **Pressable**, **Long Pressable** and **Foundation → Configuration**. | Focus is visible, moves in both directions and reaches each action. Changing a preset updates selection. A keyboard user can unlock and cancel deletion without holding a key. |
| Hold and confirm | On **Long Pressable**, release the lock early, then hold through the progress ring. Use the adjacent Unlock button. Try both ways to request Delete. Cancel once, then confirm once. | Early release does nothing. Each completed unlock adds one. Both deletion paths ask first. Only confirmation increases the demo counter. |
| Dynamic Type | Set a large accessibility text size. Repeat card selection, expansion and form editing. Rotate the iPad and try a narrow window. | Text wraps, controls remain reachable and the keyboard does not trap focus. |
| Reduce Motion | Enable it and repeat **Pressable** and **Long Pressable**. | Press scaling is suppressed. Feedback still conveys state and completion. |
| Increase Contrast | Enable it in both appearances. Inspect **Cards**, Settings errors and selections. | Text and focus remain clear. A checkmark or label distinguishes selection independently of color. |
| Reduce Transparency | Enable it, then inspect **Primitives → Glass** in both appearances. | Surfaces remain readable over contrasting backgrounds. |
| Haptics (iPhone) | With system haptics available, use **Configuration → Default** and its preview button, then repeat with **Minimal**. Compare early release and completion on **Long Pressable**. | Feedback follows the active preset. A cancelled hold gives no completion feedback. No duplicate completion pulse occurs. |

For the [0.5 components](Guide.md#summaries-and-recovery-in-05), include these
examples in the VoiceOver and Dynamic Type observations.

- In **Alert**, open and close **Some files are offline**. Listen for the warning,
  consequence and disclosure state on one button. Only an expanded notice
  should expose the count and network instructions.
- In **Progress**, verify that **Total known** has one focus stop and reports
  its state. Switch it off and on. Listen for the exact
  count once, including the scope note. With an unknown total the bar
  disappears and the known count remains. At accessibility sizes the
  metrics stack and the storage value speaks in megabytes.
- In **Empty States**, activate **Clear Filters**. Verify that **Show Favorites**
  returns to the empty result and that each action can receive focus.
- In **Chip**, select several topics in **Multi-Select**, clear the selection
  and select a topic again. Check that the summary follows the selected
  topics and that no empty clear control remains.

Restore the prior device settings. Investigate failures, fix them and start a
new record for the new commit. Move older records aside before using `--init`
again. The command never overwrites an existing record.

## Verify the record

```bash
python3 Scripts/check-release-accessibility.py
```

This checks the structure, passing observations and commit identity of a human
review. It cannot authenticate the observations. Use the [release procedure](ReleasePlan.md)
to create a local Swift tag only after the remaining checks pass. The helper
does not change GitHub permissions or intercept raw Git commands.

# Release procedure

## Next release after Swift 0.4 and MCP 1.5

The Swift and MCP packages have independent versions. Review the
[migration guide](MigratingTo0.4.md) and [changelog](../CHANGELOG.md).
Check the Swift tag, npm archive and website separately when releasing.
Keep published setup instructions on the last verified versions until
each new artifact can be installed from its public location.

### Local verification

From the package root with Xcode selected and Node.js 20+ installed, run

```bash
swift test
swift build -Xswiftc -swift-version -Xswiftc 6
swift package diagnose-api-breaking-changes 0.4.0
bash Scripts/check-examples.sh
bash Scripts/check-consumers.sh
bash Scripts/check-platforms.sh --require-all
npm ci --prefix mcp-server
npm test --prefix mcp-server
npm audit --prefix mcp-server
node mcp-server/tests/check-examples.mjs
```

Compare all three macOS products to the 0.4.0 tag. Run the
[showcase checks and physical review](AccessibilityQA.md) on the final Swift
candidate. Check all eight patterns and repeat keyboard and accessibility
checks in an isolated app checkout. For a Wirkraum trial, run
`python3 Scripts/prepare-wirkraum-check.py /path/to/app --use-library-fields`.
Open the printed folder's `ios/Wirkraum.xcodeproj`. Only the copied app
sources and project should be edited. Data and tests link to the original.
Compare address entry, delayed coordinate focus, the primary flow at AX3
and light and dark accessibility audits. Keep the shipping pin unchanged
until an app upgrade has its own review.

### Visual regression

Run `xcrun simctl list devices available` and choose an iPhone 17 Pro on
iOS 26.5. Pass its UDID to `bash Scripts/check-visuals.sh --check UDID`.
The reference images in [Tests/VisualBaselines](../Tests/VisualBaselines)
cover two themes, both appearances and two text sizes at 360 points.
Any size change or more than 0.2% of pixels changing by over eight levels
per channel fails the comparison. Review changed labels, contrast and
spacing before using `--record` on that reference simulator. Include the
reviewed PNG changes with the code that required them. On another runtime,
`--capture` checks attachment count, text growth and distinct surfaces.
It leaves the references intact. CI reports when it uses this fallback.

### Swift tag and package publication

Confirm [full CI](CI.md) on the exact commit. Use a manual run if a
documentation-only commit skipped the Apple jobs. Build DocC. Check TV
remote focus, watch input and spatial presentation for supported features.
Verify published and local setup examples, audit the packed server and
compare playground exports with the Swift and MCP fixtures.

The Swift release procedure requires a completed [physical device review](AccessibilityQA.md).
Keep the evidence private. A missing, incomplete, failed or stale review blocks
the following local tag command. Run it from a clean checkout after the other
checks pass. Set `SWIFT_VERSION` to the new version declared in LubaUI.swift.

```bash
python3 Scripts/check-release-accessibility.py --tag "$SWIFT_VERSION"
```

Verify the annotated tag points to the reviewed SHA before pushing it.
The helper never pushes or publishes. For an independent MCP release, run
`npm test` for the self-audit and separately run the Swift example checks above.
Keep the released Swift, npm and website versions independently verifiable.

## Historical procedure for Swift 0.3.0 and MCP 1.4.0

### Release scope

- **LubaCore** supplies tokens, themes, configuration, motion, accessibility,
  localization, and interaction primitives without the component catalog.
- **LubaComponents** adds ready-made views and re-exports Core.
- **LubaUI** re-exports both, preserving existing non-chart source imports.
- Chart wrappers, protocols, layout tokens, and styling are removed. Existing
  theme color helpers remain; no library target imports Apple's Charts framework.
- Configuration inheritance, chip actions, touch targets, growing text fields,
  and subtree haptic behavior are corrected.
- The README and website show real interface examples with attribution notes.
  They contain no App Store link or app download promotion.

Read the [migration guide](MigratingTo0.3.md) and [changelog](../CHANGELOG.md)
for breaking chart removals and behavior changes. Module separation does not
establish a particular reduction in final application binary size.

### Release checks

- [ ] Review the final source and run CI on its exact commit, including the
  older pinned Xcode toolchain, Swift tests, downstream consumers, iOS build,
  documented example, and packed MCP tests.
- [ ] Validate a real application against the candidate using a local package
  override. Keep its shipping dependency unchanged until that upgrade is reviewed.
- [ ] Build DocC and check README links, the mobile/desktop website, screenshot
  attribution, product names, and version labels.
- [ ] Scan the public source tree, reachable Git history, and npm archive for
  credentials; run the dependency audit and adversarial MCP tests.
- [ ] Confirm GitHub secret scanning, push protection, dependency security
  updates, and private vulnerability reporting are enabled in repository settings.
- [ ] Review the remaining public identity: the repository owner, Git history,
  and preserved license attribution are public even though demo and promotional
  copy do not foreground a personal name.

Local test logs, private application baselines, and review notes belong outside
the public release assets. CI and application validation are evidence for the
checked configurations, not a claim that every Apple platform or assistive
technology has been fully audited.

### Publication sequence

1. Commit and push the reviewed source, then wait for CI on that exact commit.
2. Commit the final changelog and reference metadata from preview to released.
   Require passing CI on that commit before creating the **0.3.0 Git tag** with
   release notes covering chart migration.
   Swift Package Manager resolves source from Git tags; there is no separate
   SwiftPM package upload for this repository.
3. Resolve that tag in a clean consumer. Update the installation examples from
   0.2.0 to 0.3.0 only once the tag exists and is verified.
4. Publish MCP 1.4.0, inspect the registry archive, and update its release notices.
5. Deploy the website after the documentation it links to is public. Verify
   screenshots, installation instructions, and the reference-file URL live.
6. Review GitHub About metadata:
   - Description: **Composable SwiftUI components, semantic themes, and
     interaction primitives for native Apple apps.**
   - Website: **https://shopofluba.de/lubaui**
   - Topics: **swift, swiftui, design-system, ios, components, accessibility, mcp**

Publishing, application upgrades, and website deployment are separate actions;
a passing local build does not perform any of them.

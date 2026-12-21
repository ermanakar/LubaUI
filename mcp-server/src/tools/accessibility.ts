import { z } from "zod";
import { contrast } from "./brand.js";

export const hexColor = z.string().regex(/^#?[0-9a-fA-F]{6}$/).describe("Opaque six-digit sRGB color, e.g. #6750A4");
const name = z.string().trim().min(1).max(100).optional();
const side = z.number().finite().min(0).max(10_000);
const pair = z.strictObject({
  name,
  foreground: hexColor,
  background: hexColor,
  usage: z.enum(["text", "largeText", "nonText"]).default("text")
    .describe("Use largeText only for qualifying large text. nonText covers meaningful graphics and control boundaries."),
});
const target = z.strictObject({
  name,
  width: side.describe("Actual interactive width in points, including tappable padding"),
  height: side.describe("Actual interactive height in points"),
  label: z.string().max(200).optional().describe("Resolved accessibility label. Omit if unknown."),
});
export const accessibilityInput = z.strictObject({
  pairs: z.array(pair).min(1).max(50).optional(),
  targets: z.array(target).min(1).max(50).optional(),
  minimumTouchTarget: z.number().min(1).max(500).default(44)
    .describe("LubaUI project minimum in points. Separate from WCAG contrast criteria."),
}).refine(value => value.pairs || value.targets, "Supply at least one color pair or touch target");

export function checkAccessibility({ pairs = [], targets = [], minimumTouchTarget }: z.infer<typeof accessibilityInput>) {
  const colors = pairs.map(({ name, foreground, background, usage }, index) => {
    const ratio = contrast(foreground, background);
    const threshold = usage === "text" ? 4.5 : 3;
    // Compare the unrounded ratio. A rounded 4.50 can still fail.
    const passes = ratio >= threshold;
    const fallback = contrast("#000000", background) > contrast("#FFFFFF", background) ? "#000000" : "#FFFFFF";
    return {
      name: name ?? "Pair " + (index + 1), foreground, background, usage,
      ratio, threshold, passes,
      ...(!passes && { suggestedForeground: fallback, suggestedRatio: contrast(fallback, background) }),
    };
  });
  const controls = targets.map(({ name, width, height, label }, index) => {
    const sizePasses = width >= minimumTouchTarget && height >= minimumTouchTarget;
    const labelStatus = label === undefined ? "unknown" : label.trim() ? "present" : "missing";
    const suggestions: string[] = [];
    if (!sizePasses) suggestions.push("Extend the hit area to at least " + minimumTouchTarget + "pt on each side inside the button label. Verify the hit region on device.");
    if (labelStatus !== "present") suggestions.push("Verify that VoiceOver announces the control's purpose without relying on its icon.");
    return { name: name ?? "Target " + (index + 1), width, height, sizePasses, labelStatus, suggestions };
  });
  return {
    colors, controls, minimumTouchTarget,
    issues: colors.filter(x => !x.passes).length + controls.filter(x => !x.sizePasses || x.labelStatus === "missing").length,
    labelsToVerify: controls.filter(x => x.labelStatus === "unknown").length,
    scope: "WCAG AA contrast for the supplied opaque colors and LubaUI touch target sizing. Verify label meaning, focus order, overlays, motion and Dynamic Type on device.",
  };
}

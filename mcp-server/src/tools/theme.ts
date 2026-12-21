import { z } from "zod";
import { hexColor } from "./accessibility.js";
import { brandPalette, contrast, radii, spacing } from "./brand.js";

export const themeInput = z.strictObject({
  accent: hexColor,
  personality: z.enum(["rounded", "minimal", "editorial"]).default("rounded"),
  density: z.enum(["compact", "comfortable", "spacious"]).default("comfortable"),
});

function preview(hex: string, dark: boolean, highContrast = false) {
  const colors = brandPalette(hex, dark, highContrast);
  return {
    colors,
    contrastRatios: {
      titleOnBackground: contrast(colors.textPrimary, colors.background),
      secondaryOnSurface: contrast(colors.textSecondary, colors.surface),
      accentOnSubtle: contrast(colors.accent, colors.accentSubtle),
      labelOnAccent: contrast(colors.textOnAccent, colors.accent),
      labelOnPressedAccent: contrast(colors.textOnAccent, colors.accentHover),
      labelOnSuccess: contrast(colors.textOnSuccess, colors.success),
      labelOnWarning: contrast(colors.textOnWarning, colors.warning),
      labelOnError: contrast(colors.textOnError, colors.error),
    },
  };
}

export function generateTheme({ accent, density, personality }: z.infer<typeof themeInput>) {
  const digits = accent.replace(/^#/, "").toUpperCase();
  const hex = "#" + digits;
  const font = personality === "rounded" ? "rounded" : "system";
  return {
    accent: hex, density, personality,
    swift: ".lubaTheme(.brand(hex: 0x" + digits + ", personality: ." + personality + ", density: ." + density + "))",
    usage: "Apply outside the view reading @LubaEnvironment. Use luba.colors, luba.spacing, luba.radius and luba.fonts inside the child. Requires the LubaUI 0.4 preview.",
    spacing: spacing[density],
    radius: { none: 0, ...radii[personality], full: 9999 },
    typography: { titles: personality === "editorial" ? "serif" : font, body: font, code: "monospaced" },
    light: preview(hex, false), dark: preview(hex, true),
    highContrast: { light: preview(hex, false, true), dark: preview(hex, true, true) },
    scope: "The seed may be adjusted for contrast. Ratios cover these opaque role pairs only. Check actual controls with both appearances and Dynamic Type.",
  };
}

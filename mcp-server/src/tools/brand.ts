// Mirror LubaBrandPalette's integer sRGB interpolation exactly. Keep this
// module dependency-free so the web playground and CLI can share fixtures.
export const spacing = {
  compact:     { xxs: 2, xs: 4, sm: 6,  md: 8,  lg: 12, xl: 16, xxl: 24, xxxl: 32, huge: 48 },
  comfortable: { xxs: 2, xs: 4, sm: 8,  md: 12, lg: 16, xl: 24, xxl: 32, xxxl: 48, huge: 64 },
  spacious:    { xxs: 2, xs: 6, sm: 10, md: 16, lg: 20, xl: 28, xxl: 40, xxxl: 56, huge: 72 },
} as const;

export const radii = {
  rounded:   { xs: 6, sm: 10, md: 16, lg: 20, xl: 28 },
  minimal:   { xs: 2, sm: 4,  md: 6,  lg: 8,  xl: 12 },
  editorial: { xs: 3, sm: 6,  md: 10, lg: 14, xl: 20 },
} as const;

function rgb(hex: string) {
  if (!/^#?[\da-f]{6}$/i.test(hex)) throw new Error("Expected an opaque sRGB hex color");
  const value = Number.parseInt(hex.replace(/^#/, ""), 16);
  return [value >> 16, (value >> 8) & 255, value & 255];
}

function mix(a: string, b: string, percent: number) {
  const end = rgb(b);
  return "#" + rgb(a).map((channel, index) =>
    Math.round((channel * (100 - percent) + end[index] * percent) / 100)
      .toString(16).padStart(2, "0")
  ).join("").toUpperCase();
}

function luminance(hex: string) {
  const [r, g, b] = rgb(hex).map(channel => {
    const value = channel / 255;
    return value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

export function contrast(foreground: string, background: string) {
  const a = luminance(foreground), b = luminance(background);
  return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
}

export function brandPalette(hex: string, dark: boolean, highContrast = false) {
  const ink = dark ? "#FFFFFF" : "#000000";
  const onColor = dark ? "#000000" : "#FFFFFF";
  const surface = dark ? "#171717" : "#FFFFFF";
  const surfaceTertiary = dark ? "#2A2A2A" : "#EFEFEF";
  const primary = dark ? "#F5F5F5" : "#1A1A1A";
  const threshold = highContrast ? 7 : 4.5;
  function role(seed: string) {
    const subtle = mix(surface, seed, 10);
    for (let percent = 0; percent < 100; percent++) {
      const color = mix(seed, ink, percent);
      if (contrast(color, subtle) >= threshold && contrast(color, surfaceTertiary) >= threshold) {
        return { color, subtle };
      }
    }
    return { color: ink, subtle };
  }

  const accent = role(hex);
  const success = role("#4A7C59");
  const warning = role("#B8860B");
  const error = role("#B54A4A");
  return {
    background: dark ? "#0D0D0D" : "#FAFAFA",
    surface,
    surfaceSecondary: dark ? "#212121" : "#F5F5F5",
    surfaceTertiary,
    textPrimary: highContrast ? ink : primary,
    textSecondary: highContrast ? primary : dark ? "#B3B3B3" : "#525252",
    accent: accent.color,
    accentHover: mix(accent.color, ink, 12),
    accentSubtle: accent.subtle,
    textOnAccent: onColor,
    success: success.color,
    successSubtle: success.subtle,
    textOnSuccess: onColor,
    warning: warning.color,
    warningSubtle: warning.subtle,
    textOnWarning: onColor,
    error: error.color,
    errorSubtle: error.subtle,
    textOnError: onColor,
    info: accent.color,
    infoSubtle: accent.subtle,
  };
}

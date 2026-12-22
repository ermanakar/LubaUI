import { validateRadius, validateSpacing } from "./validate.js";

// Preserve line numbers without interpreting interpolations or echoing the
// caller's source. Swift supports nested comments and raw/multiline strings.
function maskSwift(source: string) {
  const chars = source.split("");
  let depth = 0;
  let terminator = "";
  let raw = false;
  function mask(from: number, count: number) {
    for (let i = from; i < from + count && i < chars.length; i++) {
      if (chars[i] !== "\n") chars[i] = " ";
    }
    return from + count;
  }
  for (let i = 0; i < chars.length;) {
    if (terminator) {
      if (source.startsWith(terminator, i)) {
        i = mask(i, terminator.length);
        terminator = "";
      } else {
        i = mask(i, !raw && chars[i] === "\\" ? 2 : 1);
      }
    } else if (source.startsWith("/*", i)) {
      depth++;
      i = mask(i, 2);
    } else if (depth > 0) {
      if (source.startsWith("*/", i)) {
        depth--;
        i = mask(i, 2);
      } else i = mask(i, 1);
    } else if (source.startsWith("//", i)) {
      const end = source.indexOf("\n", i);
      i = mask(i, (end < 0 ? chars.length : end) - i);
    } else if (chars[i] === '"' || chars[i] === "#") {
      let start = i;
      while (chars[start] === "#") start++;
      if (chars[start] !== '"') {
        i = start;
        continue;
      }
      const quotes = source.startsWith('"""', start) ? '"""' : '"';
      raw = start > i;
      terminator = quotes + "#".repeat(start - i);
      i = mask(i, terminator.length);
    } else i++;
  }
  return chars.join("");
}

interface Finding {
  line: number;
  rule: string;
  suggestion: string;
}

// Recognize only the documented sibling-button pattern. Check the original
// closure too: masking turns archive("x") into what looks like archive().
function hasHoldAlternative(lines: string[], original: string[], index: number) {
  const gesture = /\.(?:onLongPressGesture|lubaLongPressable)\b/.exec(lines[index]);
  if (!gesture || !/^\s*(?:Luba)?Button\b/.test(lines[index + 1] ?? "")) return false;
  const shortcut = original[index].slice(gesture.index + gesture[0].length);
  const handler = /^(?:\([^(){}]*\))?\s*\{\s*([\w.]+)\(\s*\)\s*\}\s*$/.exec(shortcut)?.[1];
  const button = /^\s*(?:Luba)?Button\s*\(\s*"[^"\s][^"]*"\s*\)\s*\{\s*([\w.]+)\(\s*\)\s*\}\s*$/.exec(original[index + 1]);
  return !!handler && handler === button?.[1] &&
    !/^\s*\.(?:hidden|accessibilityHidden|disabled)\b/.test(lines[index + 2] ?? "");
}

export function auditView(source: string) {
  const normalized = source.replace(/\r\n?/g, "\n");
  const lines = maskSwift(normalized).split("\n");
  const original = normalized.split("\n");
  const findings: Finding[] = [];
  const limit = 50;
  for (const [index, line] of lines.entries()) {
    if (findings.length >= limit) break;
    const add = (rule: string, suggestion: string) => {
      if (findings.length < limit) findings.push({ line: index + 1, rule, suggestion });
    };
    for (const m of line.matchAll(/(\.padding\(\s*(?:\.[\w]+\s*,\s*)?|\bspacing:\s*|\.cornerRadius\(\s*|\bcornerRadius:\s*)(\d+(?:\.\d+)?)(?=\s*[,)])/g)) {
      const value = Number(m[2]);
      if (value === 0 || !Number.isFinite(value)) continue;
      const isRadius = m[1].includes("cornerRadius");
      const check = isRadius ? validateRadius(value) : validateSpacing(value);
      const nearest = check.token ?? check.suggestion;
      add(isRadius ? "literal-radius" : "literal-spacing",
        "Consider luba." + (isRadius ? "radius." : "spacing.") + nearest.name +
        " (" + nearest.value + "pt on the default scale) for " + value + "pt. Review the active theme before replacing.");
    }
    if (/\bLuba(?:Spacing|Radius|Typography|Colors)\./.test(line)) {
      add("static-token", "In view bodies use @LubaEnvironment and luba.spacing, luba.radius, luba.fonts or luba.colors to inherit theme overrides.");
    }
    if (/\bColor\s*\(\s*(?:hex|red|white|hue)\s*:|(?:\bColor\.|\.(?:foregroundColor|foregroundStyle|background|tint|fill)\(\s*\.)(?:red|orange|yellow|green|mint|teal|cyan|blue|indigo|purple|pink|brown|black|white|gray)\b/.test(line)) {
      add("literal-color", "Choose a semantic role such as luba.colors.textPrimary or luba.colors.error. Verify both appearances.");
    }
    if (/\.system\(\s*size\s*:|\.custom\([^)]{0,180}\bfixedSize\s*:/.test(line)) {
      add("fixed-font", "Use a Dynamic Type role such as luba.fonts.body for reading text. Fixed sizes can be appropriate for decorative symbols.");
    }
    if (/\.(?:onTapGesture|lubaPressable)\b/.test(line)) {
      add("gesture-action", "For primary actions, prefer a native Button with .buttonStyle(LubaPressableButtonStyle()) for keyboard and VoiceOver support.");
    }
    if (/\.(?:onLongPressGesture|lubaLongPressable)\b/.test(line) &&
        !hasHoldAlternative(lines, original, index)) {
      add("hold-action", "Check for a visible Button that offers the same action and confirmation flow to VoiceOver and keyboard users.");
    }
    if (/\bLubaIconButton\s*\(\s*icon\s*:/.test(line)) {
      add("icon-initializer", "Pass the symbol name as the first, unlabeled argument to LubaIconButton.");
    }
    if (/\bLuba(?:BarChart|GroupedBarChart|LineChart|MultiLineChart|PieChart|Sparkline|ChartLegend|ChartSkeleton|ChartEmptyState)\s*\(|\.lubaChartStyle\s*\(/.test(line)) {
      add("retired-chart", "Migrate chart wrappers to Swift Charts. LubaUI 0.3 removed these APIs.");
    }
    if (/\bView\s*\(\s*\)/.test(line)) {
      add("view-placeholder", "SwiftUI.View is a protocol. Attach the modifier to a concrete view such as a LubaButton.");
    }
    if (/\bLubaIconButton\s*\(/.test(line) &&
        !/\.accessibilityLabel\s*\(/.test(line) &&
        !/^\s*\.accessibilityLabel\s*\(/.test(lines[index + 1] ?? "")) {
      add("icon-label", "Check the announced action. Override the symbol name with .accessibilityLabel using a localized verb.");
    }
    if (/\bwithAnimation\s*[(\{]|\.animation\(\s*\.(?:spring|easeInOut|easeIn|easeOut|linear|bouncy|smooth)\b/.test(line)) {
      add("motion", "Route animation through luba.motion so the system Reduce Motion setting is respected.");
    }
  }
  return {
    findings, limitReached: findings.length === limit,
    scope: "Heuristic review of common single-line SwiftUI expressions using default token scales. Comments and strings are skipped. No type resolution, file access or execution. Verify dynamic values, gestures, label associations and hit areas in the app.",
  };
}

import { readFileSync } from "node:fs";
import { join } from "node:path";
import { z } from "zod";
import { dataDir } from "../utils/paths.js";
import { primitivesData } from "./lookup.js";

const pattern = z.strictObject({
  id: z.string().regex(/^[a-z_]+$/),
  title: z.string().min(1), description: z.string().min(1),
  accessibility: z.array(z.string().min(1)).min(1),
  source: z.string().min(1),
});
// A fixed resource in the package. User input is never used as a path.
const patterns = z.array(pattern).min(1).parse(
  JSON.parse(readFileSync(join(dataDir, "patterns.json"), "utf8"))
);
export const patternIndex = patterns.map(({ id, title, description }) => ({ id, title, description }));
export const patternInput = z.strictObject({
  id: z.enum(patterns.map(p => p.id)).optional().describe("Omit to list the available screen patterns"),
});

export function getPattern({ id }: z.infer<typeof patternInput>) {
  if (!id) return { patterns: patternIndex };
  const entry = patterns.find(p => p.id === id);
  if (!entry) throw new Error("Unknown screen pattern");
  return entry;
}

const keywords: Record<string, string[]> = {
  authentication: ["login", "log in", "logging in", "signin", "sign in", "signup", "sign up", "registration", "register", "password", "credentials", "auth"],
  settings: ["preferences", "toggles", "account", "notifications", "profile", "privacy", "delete account"],
  onboarding: ["welcome", "introduction", "walkthrough", "first run", "tutorial", "tour"],
  search_results: ["search", "results", "filters", "filter", "list", "empty state", "catalog"],
  dashboard: ["overview", "statistics", "stats", "metrics", "analytics", "summary", "finance"],
  detail: ["details", "inspector", "expand", "expandable", "metadata", "disclosure", "accordion"],
  subscription: ["subscribe", "paywall", "pricing", "plans", "upgrade", "trial", "purchase"],
  offline: ["network", "connection", "connectivity", "sync", "cached", "cache", "retry", "no internet"],
};
const recipes = [
  { match: /\b(expand\w*|disclosure|accordion|collapse|collapsible)\b/, primitive: "lubaExpandable",
    guidance: "Drive expansion with a native Button and a Bool binding. Announce the current state and keep focus on the trigger." },
  { match: /\b(tap\w*|(?<!long )press\w*|feedback|click\w*|haptic\w*)\b/, primitive: "lubaPressable",
    guidance: "Apply LubaPressableButtonStyle to a native Button. Keep independent actions outside its label." },
  { match: /\b(swipe\w*|archive|row actions)\b/, primitive: "lubaSwipeable",
    guidance: "Provide a visible alternative alongside the built-in accessibility actions. Disable full swipe for irreversible operations." },
  { match: /\b(loading|shimmer\w*|skeleton\w*|placeholder\w*)\b/, primitive: "lubaShimmerable",
    guidance: "Show one labeled progress indicator and hide decorative placeholders from VoiceOver. Retain the prior data during refresh." },
  { match: /\b(hold|long press)\b/, primitive: "lubaLongPressable",
    guidance: "Provide an equivalent keyboard and VoiceOver action that follows the same confirmation flow." },
  { match: /\b(glass|frosted|translucent)\b/, primitive: "lubaGlass",
    guidance: "Keep glass to a small group of related controls. Test with reduced transparency." },
];

function normalize(text: string) {
  return " " + text.toLowerCase().replace(/[^a-z0-9]+/g, " ").trim() + " ";
}

export function suggestComposition(description: string) {
  const input = normalize(description);
  const candidates = patterns.map(p => {
    const terms = new Set([p.id.replaceAll("_", " "), ...(keywords[p.id] ?? [])]);
    const matched = [...terms].filter(term => input.includes(normalize(term)));
    const score = matched.length + (matched.includes(p.id.replaceAll("_", " ")) ? 2 : 0);
    return { p, score, matched };
  }).filter(c => c.score).sort((a, b) => b.score - a.score);

  const suggestions = candidates.slice(0, 3).map(({ p, matched }) => {
    const components = [...new Set(p.source.match(/\bLuba[A-Z]\w*(?=\s*[(\{])/g) ?? [])];
    return {
      id: p.id, title: p.title, matched, description: p.description, components,
      accessibility: p.accessibility, retrieve: { tool: "get_pattern", arguments: { id: p.id } },
    };
  });
  const interactions = recipes.filter(recipe => recipe.match.test(input)).map(({ primitive, guidance }) => ({
    primitive, guidance, example: primitivesData.find(p => p.name === primitive)?.example,
  }));
  const guidance = [];
  if (/\b(delete|remove|destroy|destructive|erase)\b/.test(input)) {
    guidance.push("Separate destructive actions from routine controls. Ask for explicit confirmation in a native confirmationDialog before making a change.");
  }
  if (/\b(form|validate|validation|input)\b/.test(input)) {
    guidance.push("Use LubaTextField with an inline error and a labeled LubaButton. Move focus to the first invalid input after submission.");
  }
  if (!suggestions.length && !interactions.length && !guidance.length) {
    guidance.push("No direct match. Browse get_pattern({}) or describe the screen and interaction in English.");
  }
  return { suggestions, interactions, guidance };
}

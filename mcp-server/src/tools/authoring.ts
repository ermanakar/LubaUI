import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { z } from "zod";
import { accessibilityInput, checkAccessibility } from "./accessibility.js";
import { auditView } from "./audit.js";
import { getPattern, patternInput, suggestComposition } from "./patterns.js";
import { generateTheme, themeInput } from "./theme.js";

const annotations = { readOnlyHint: true, destructiveHint: false, idempotentHint: true, openWorldHint: false };
function reply(result: Record<string, unknown>) {
  return { content: [{ type: "text" as const, text: JSON.stringify(result) }], structuredContent: result };
}

export function registerAuthoringTools(server: McpServer) {
  server.registerTool("generate_theme", {
    description: "Generate LubaUI 0.4 preview Swift, light/dark palettes, increased-contrast variants and token values for a brand color.",
    inputSchema: themeInput, annotations,
  }, input => reply(generateTheme(input)));

  server.registerTool("get_pattern", {
    description: "List available SwiftUI screens, or fetch one complete local example by id with accessibility checks. Uses bundled samples only.",
    inputSchema: patternInput, annotations,
  }, input => reply(getPattern(input)));

  server.registerTool("suggest_composition", {
    description: "Describe a screen or interaction in English for ranked LubaUI patterns, matching components and composable primitives.",
    inputSchema: z.strictObject({ description: z.string().trim().min(1).max(500) }), annotations,
  }, ({ description }) => reply(suggestComposition(description)));

  server.registerTool("audit_view", {
    description: "Review supplied SwiftUI source heuristically for fixed colors, spacing, radii, fonts, gestures, labels and motion. Never reads paths or executes code.",
    inputSchema: z.strictObject({
      source: z.string().min(1).max(32_768).describe("SwiftUI source text, up to 32768 characters. Do not send secrets."),
    }), annotations,
  }, ({ source }) => reply(auditView(source)));

  server.registerTool("check_accessibility", {
    description: "Check at least one pair of opaque sRGB colors or one control with measured hit dimensions in points. Reports contrast, touch targets and label checks.",
    inputSchema: accessibilityInput, annotations,
  }, input => reply(checkAccessibility(input)));
}

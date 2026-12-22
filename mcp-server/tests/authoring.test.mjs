import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { checkAccessibility, accessibilityInput } from '../dist/tools/accessibility.js';
import { auditView } from '../dist/tools/audit.js';
import { brandPalette, contrast, radii, spacing } from '../dist/tools/brand.js';
import { generateTheme, themeInput } from '../dist/tools/theme.js';
import { getPattern, patternIndex, suggestComposition } from '../dist/tools/patterns.js';
import { tokensData } from '../dist/tools/lookup.js';

test('brand colors match the fixtures shared with Swift', () => {
  const fixtures = JSON.parse(readFileSync(new URL('./brand-vectors.json', import.meta.url), 'utf8'));
  for (const { hex, dark, highContrast, expected } of fixtures) {
    assert.deepEqual(brandPalette(hex, dark, highContrast), expected);
  }
  assert.equal(contrast('#ffffff', '#000000'), 21);
  assert.equal(contrast('#123456', '#123456'), 1);
});

test('generated themes preserve design choices and resolve readable semantic text', () => {
  const base = generateTheme(themeInput.parse({ accent: '6750a4' }));
  assert.equal(base.accent, '#6750A4');
  assert.match(base.swift, /\.brand\(hex: 0x6750A4, personality: \.rounded, density: \.comfortable\)/);
  assert.equal(base.spacing.lg, 16);
  assert.equal(base.radius.md, 16);
  assert.equal(base.typography.body, 'rounded');
  for (const personality of Object.keys(radii)) {
    for (const density of Object.keys(spacing)) {
      const theme = generateTheme(themeInput.parse({ accent: '#FFFFFF', personality, density }));
      assert.deepEqual(theme.spacing, spacing[density]);
      assert.deepEqual(theme.radius, { none: 0, ...radii[personality], full: 9999 });
      assert.equal(theme.typography.code, 'monospaced');
      assert.notEqual(theme.light.colors.accent, theme.accent);
    }
  }
  // Deterministic gamut sample, including extremes in every channel.
  const channels = ['00', '40', '80', 'C0', 'FF'];
  for (const r of channels) for (const g of channels) for (const b of channels) {
    const theme = generateTheme(themeInput.parse({ accent: r + g + b }));
    for (const mode of ['light', 'dark']) {
      for (const [variant, threshold] of [[theme[mode], 4.5], [theme.highContrast[mode], 7]]) {
        for (const [key, ratio] of Object.entries(variant.contrastRatios)) {
          assert.ok(ratio >= threshold, [theme.accent, mode, key, ratio, threshold].join(' '));
        }
      }
    }
  }
});

test('default status labels pass normal text AA in light and dark', () => {
  const tokens = [...tokensData.colors.semantic, ...tokensData.colors.text];
  for (const role of ['Success', 'Warning', 'Error']) {
    const text = tokens.find(x => x.name === 'textOn' + role);
    const background = tokens.find(x => x.name === role.toLowerCase());
    for (const mode of ['light', 'dark']) {
      assert.ok(contrast(text[mode], background[mode]) >= 4.5, role + ' ' + mode);
    }
  }
});

test('accessibility distinguishes text from graphics and unknown labels from missing ones', () => {
  const oldWarning = { foreground: '#FFFFFF', background: '#B8860B' };
  const report = checkAccessibility(accessibilityInput.parse({
    pairs: [oldWarning, { ...oldWarning, usage: 'largeText' }, { ...oldWarning, usage: 'nonText' }],
    targets: [
      { name: 'Close', width: 42, height: 44, label: 'Close' },
      { width: 44, height: 44, label: ' ' },
      { width: 44, height: 44 },
    ],
  }));
  assert.equal(report.issues, 3);
  assert.equal(report.labelsToVerify, 1);
  assert.deepEqual(report.colors.map(p => p.passes), [false, true, true]);
  assert.equal(report.colors[0].suggestedForeground, '#000000');
  assert.ok(report.colors[0].suggestedRatio >= 4.5);
  assert.deepEqual(report.controls.map(t => t.labelStatus), ['present', 'missing', 'unknown']);
  assert.deepEqual(report.controls.map(t => t.sizePasses), [false, true, true]);
  assert.equal(checkAccessibility(accessibilityInput.parse({
    targets: [{ width: 44, height: 44, label: 'More' }], minimumTouchTarget: 48,
  })).issues, 1);
});

test('audit preserves lines, skips comments and literals, and caps long reports', () => {
  const review = auditView([
    'Text("secret .padding(12) // .foregroundStyle(.red)")',
    '/* /* .padding(12) */',
    ' LubaIconButton("folder") {} */',
    'let example = #".padding(17)"#',
    'let long = """',
    ' .onTapGesture {}',
    ' """',
    'VStack(spacing: 16) {',
    '    Text("Hi").font(.system(size: 12)).foregroundStyle(.red)',
    '        .padding(.horizontal, 14).cornerRadius(12)',
    '        .onTapGesture {} // .foregroundStyle(.black)',
    '    LubaIconButton("heart") {}',
    '        .accessibilityLabel("Like")',
    '    LubaIconButton("heart") {}',
    '    LubaBadge("Saved").padding(LubaSpacing.sm)',
    '    withAnimation { show.toggle() }',
    '}',
  ].join('\r\n'));
  assert.deepEqual(review.findings.map(x => [x.line, x.rule]), [
    [8, 'literal-spacing'], [9, 'literal-color'], [9, 'fixed-font'],
    [10, 'literal-spacing'], [10, 'literal-radius'], [11, 'gesture-action'],
    [14, 'icon-label'], [15, 'static-token'], [16, 'motion'],
  ]);
  assert.match(review.findings[0].suggestion, /luba\.spacing\.lg/);
  assert.equal(JSON.stringify(review).includes('secret'), false);
  assert.equal(review.limitReached, false);
  const clipped = auditView('.padding(14)'.repeat(90));
  assert.equal(clipped.findings.length, 50);
  assert.equal(clipped.limitReached, true);
  assert.deepEqual(auditView('Text("Title").font(luba.fonts.title).padding(luba.spacing.md)').findings, []);
});

test('screen patterns match reviewed Swift source byte for byte', () => {
  const expected = ['authentication', 'dashboard', 'detail', 'offline', 'onboarding', 'search_results', 'settings', 'subscription'];
  assert.deepEqual(patternIndex.map(p => p.id).sort(), expected);
  assert.deepEqual(getPattern({}).patterns, patternIndex);
  for (const id of expected) {
    const sample = getPattern({ id });
    const file = id.split('_').map(s => s[0].toUpperCase() + s.slice(1)).join('');
    const swift = readFileSync(new URL('../../Examples/Patterns/' + file + '.swift', import.meta.url), 'utf8');
    assert.equal(sample.source, swift);
    assert.ok(sample.accessibility.length > 0);
    assert.equal(suggestComposition(sample.title).suggestions[0].id, id);
  }
});

test('composition suggestions combine an actual pattern with independent interactions', () => {
  const suggestion = suggestComposition('Settings page with expandable preferences and swipe to delete');
  const best = suggestion.suggestions[0];
  assert.equal(best.id, 'settings');
  assert.ok(best.components.includes('LubaToggle'));
  assert.equal(getPattern(best.retrieve.arguments).title, best.title);
  assert.deepEqual(suggestion.interactions.map(p => p.primitive), ['lubaExpandable', 'lubaSwipeable']);
  assert.match(suggestion.guidance[0], /confirmationDialog/);
  assert.equal(suggestComposition('log in with a password').suggestions[0].id, 'authentication');
  assert.deepEqual(suggestComposition('playlist').suggestions, []);
  assert.equal(suggestComposition('signup form').suggestions[0].id, 'authentication');
  assert.deepEqual(suggestComposition('long press to archive').interactions.map(x => x.primitive), ['lubaSwipeable', 'lubaLongPressable']);
  assert.deepEqual(suggestComposition('long press').interactions.map(x => x.primitive), ['lubaLongPressable']);
});

test('0.4 catalog matches native material and status token values', () => {
  const swiftTokens = file => readFileSync(new URL('../../Sources/LubaCore/Tokens/' + file + '.swift', import.meta.url), 'utf8');
  const primitives = swiftTokens('LubaPrimitives');
  for (const token of tokensData.glass.tokens) {
    if (token.name === 'cornerRadius') continue;
    const declaration = 'glass' + token.name[0].toUpperCase() + token.name.slice(1);
    const match = primitives.match(new RegExp(declaration + ': CGFloat = ([\\d.]+)'));
    assert.equal(Number(match?.[1]), token.value, declaration);
  }
  const palette = swiftTokens('LubaColors');
  for (const token of [...tokensData.colors.semantic, ...tokensData.colors.accent]) {
    const declaration = new RegExp(
      'static let ' + token.name + ' = adaptive\\(\\s*light: Color\\(hex: 0x([\\dA-F]{6})\\),\\s*dark: Color\\(hex: 0x([\\dA-F]{6})\\)'
    );
    const match = palette.match(declaration);
    assert.ok(match, token.name);
    assert.equal('#' + match[1], token.light);
    assert.equal('#' + match[2], token.dark);
  }
});

test('audit catches invalid constructors and retired chart wrappers', () => {
  const { findings } = auditView([
    'View().lubaToast(isPresented: $open, message: "Saved")',
    'LubaIconButton(icon: "ellipsis") { showMenu() }.accessibilityLabel("Menu")',
    'LubaGroupedBarChart(data: values)',
  ].join('\n'));
  assert.deepEqual(findings.map(f => f.rule), ['view-placeholder', 'icon-initializer', 'retired-chart']);
});

test('documented authoring requests are valid tool inputs', () => {
  const docs = readFileSync(new URL('../README.md', import.meta.url), 'utf8');
  const examples = [...docs.matchAll(/```json\n([\s\S]*?)\n```/g)].map(m => JSON.parse(m[1]));
  assert.equal(examples.length, 5);
  assert.equal(generateTheme(themeInput.parse(examples[0])).typography.titles, 'serif');
  assert.equal(getPattern(examples[1]).id, 'settings');
  assert.equal(suggestComposition(examples[2].description).suggestions[0].id, 'settings');
  assert.deepEqual(auditView(examples[3].source).findings.map(f => f.rule),
    ['literal-spacing', 'literal-color', 'gesture-action']);
  assert.equal(checkAccessibility(accessibilityInput.parse(examples[4])).issues, 1);
});

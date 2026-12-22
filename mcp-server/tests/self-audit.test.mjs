import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';
import { auditView } from '../dist/tools/audit.js';
import { radii, spacing } from '../dist/tools/brand.js';
import { componentsData, primitivesData } from '../dist/tools/lookup.js';
import { getPattern, patternIndex, suggestComposition } from '../dist/tools/patterns.js';
import { generateTheme, themeInput } from '../dist/tools/theme.js';

// Keep the first line of the snippet so audit_view diagnostics point directly
// to the original Markdown or Swift documentation comment.
function swiftBlocks(file, text) {
  const snippets = [];
  // Source headers use // and API comments use ///. Preserve blank lines so
  // findings can be traced to the original source.
  if (file.endsWith('.swift')) text = text.replace(/^[ \t]*\/\/\/? ?/gm, '');
  const lines = text.split(/\r?\n/);
  let fence;
  for (const [i, line] of lines.entries()) {
    const marker = line.match(/^\s*(`{3,}|~{3,})(.*)$/);
    if (!marker) continue;
    const [, delimiter, info] = marker;
    if (!fence) {
      fence = { delimiter, swift: /^swift\b/i.test(info.trim()), start: i + 1 };
    } else if (delimiter.startsWith(fence.delimiter) && !info.trim()) {
      if (fence.swift) {
        snippets.push({ file, firstLine: fence.start + 1, source: lines.slice(fence.start, i).join('\n') });
      }
      fence = undefined;
    }
  }
  assert.ok(!fence, file + ':' + fence?.start + ' unclosed fence');
  return snippets;
}

// The showcase uses literal CopyableCode calls and CodeBlock sections with
// one or more Text literals. Fail on unfamiliar formats instead of skipping
// newly introduced examples. Never evaluate Swift or interpolated input.
function showcaseBlocks(file, text) {
  const snippets = [];
  const lines = text.split(/\r?\n/);
  let end;
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i].trim();
    const location = file + ':' + (i + 1);
    if (/^CodeBlock\b/.test(line)) {
      assert.equal(line, 'CodeBlock {', location);
      end = lines[i].replace(/CodeBlock.*$/, '}');
    } else if (end && lines[i].trimEnd() === end) {
      end = undefined;
    } else if (end && line === 'Text("""') {
      const close = lines.findIndex((s, j) => j > i && s.trim() === '""")');
      assert.ok(close > i, location + ' unclosed example');
      snippets.push({ file, firstLine: i + 2, source: lines.slice(i + 1, close).join('\n') });
      i = close;
    } else if (/^CopyableCode\b/.test(line) || (end && /^Text\b/.test(line))) {
      if (file.endsWith('/ThemeScreen.swift') && line === 'CopyableCode(code: code)') {
        console.log(location, 'generates code at runtime. Only static showcase examples are audited.');
        continue;
      }
      const match = line.match(/^(?:Text\(|CopyableCode\(code:\s*)(".*")\)$/);
      assert.ok(match, location + ' expected a string literal');
      snippets.push({ file, firstLine: i + 1, source: JSON.parse(match[1]) });
    } else if (end && line && !line.startsWith('.')) {
      assert.fail(location + ' unexpected CodeBlock content');
    }
  }
  assert.ok(!end, file + ' unclosed CodeBlock');
  return snippets;
}

function check(snippets) {
  assert.ok(snippets.length > 0, 'No examples found');
  const failures = [];
  for (const { file, source, firstLine = 1 } of snippets) {
    assert.ok(source?.trim(), file + ':' + firstLine + ' empty example');
    const { findings, limitReached } = auditView(source);
    for (const { line, rule, suggestion } of findings) {
      failures.push(file + ':' + (firstLine + line - 1) + ' [' + rule + '] ' + suggestion);
    }
    if (limitReached) failures.push(file + ' reached the audit_view finding limit');
  }
  if (failures.length) assert.fail(failures.join('\n'));
}

test('audit_view checks Swift documentation and complete example files', () => {
  const root = fileURLToPath(new URL('../../', import.meta.url));
  // Include new examples before they are staged, but exclude generated files,
  // local instructions, SwiftPM checkouts and installed packages.
  const files = execFileSync('git', [
    'ls-files', '--cached', '--others', '--exclude-standard', '-z', '--',
    '*.md', 'llms.txt', 'Sources/*.swift', 'Examples/*.swift', 'LubaUIShowcase/*/Screens/*.swift',
  ], { cwd: root, encoding: 'utf8' }).split('\0').filter(Boolean);
  const snippets = [];
  for (const file of files) {
    const text = readFileSync(join(root, file), 'utf8');
    if (file.startsWith('Examples/') && file.endsWith('.swift')) {
      snippets.push({ file, source: text });
    } else if (file.startsWith('LubaUIShowcase/') && file.endsWith('.swift')) {
      snippets.push(...showcaseBlocks(file, text));
    } else {
      snippets.push(...swiftBlocks(file, text));
    }
  }
  for (const expected of [
    /^README\.md$/, /^llms\.txt$/, /^docs\/Guide\.md$/, /^mcp-server\/README\.md$/,
    /\.docc\//, /^Sources\/.*\.swift$/, /^Examples\/Patterns\/.*\.swift$/, /^Examples\/SettingsExample\.swift$/,
    /\/PressableScreen\.swift$/, /\/LongPressableScreen\.swift$/, /\/ComposabilityScreen\.swift$/,
  ]) {
    assert.ok(snippets.some(s => expected.test(s.file)), 'No Swift examples in ' + expected);
  }
  const examples = snippets.filter(s => !s.firstLine).length;
  const showcase = snippets.filter(s => s.file.startsWith('LubaUIShowcase/') && s.file.endsWith('.swift')).length;
  console.log('Auditing', snippets.length - examples - showcase, 'Swift documentation snippets,',
    showcase, 'showcase snippets and', examples, 'example files');
  check(snippets);
});

test('showcase snippets are unwrapped before auditing with the correct location', () => {
  const snippets = showcaseBlocks('Demo.swift', [
    'CopyableCode(code: "Text(\\"Done\\").padding(14)")',
    'CodeBlock {', '    Text("""', '    Text("Done").foregroundStyle(.red)', '    """)', '}',
  ].join('\n'));
  assert.throws(() => check(snippets), /Demo.swift:1 \[literal-spacing\].*\nDemo.swift:4 \[literal-color\]/);
  assert.throws(() => showcaseBlocks('Demo.swift', 'CopyableCode(code: source)'), /expected a string literal/);
});

test('audit_view checks MCP catalog examples, patterns, composition and theme output', () => {
  const interactions = suggestComposition('tap and hold, archive swipe, disclosure, loading, glass').interactions;
  assert.equal(interactions.length, 6);
  const themes = Object.keys(radii).flatMap(personality => Object.keys(spacing).map(density => {
    const input = themeInput.parse({ accent: '#6750A4', personality, density });
    return { file: 'generate_theme/' + personality + '/' + density, source: generateTheme(input).swift };
  }));
  const snippets = [
    ...[...componentsData, ...primitivesData].map(({ name, example }) => ({ file: name, source: example })),
    ...patternIndex.map(({ id }) => ({ file: 'get_pattern/' + id, source: getPattern({ id }).source })),
    ...interactions.map(({ primitive, example }) => ({ file: 'suggest_composition/' + primitive, source: example })),
    ...themes,
  ];
  console.log('Auditing', componentsData.length, 'components,', primitivesData.length, 'primitives,',
    patternIndex.length, 'patterns,', interactions.length, 'interactions and', themes.length, 'themes');
  check(snippets);
});

test('self-audit catches broken docs and reports original lines', () => {
  const snippets = swiftBlocks('Guide.md', [
    '~~~text', '~~~', '  ~~~Swift', '// .lubaPressable { }', 'Text("Open").lubaPressable { open() }', '  ~~~',
  ].join('\r\n'));
  assert.equal(snippets.length, 1);
  assert.throws(() => check(snippets), /Guide.md:5 \[gesture-action\]/);
  assert.throws(() => swiftBlocks('Guide.md', '~~~swift\nText("Open")'), /unclosed fence/);
  assert.throws(() => check(swiftBlocks('Guide.md', '~~~swift\n~~~')), /empty example/);
  for (const prefix of ['//  ', '    /// ']) {
    const header = ['~~~swift', 'Text("Hold").onLongPressGesture { save() }', '~~~']
      .map(line => prefix + line).join('\n');
    assert.throws(() => check(swiftBlocks('Card.swift', header)), /Card.swift:2 \[hold-action\]/);
  }
});

test('long presses need a visible alternative that calls the same handler', () => {
  for (const gesture of ['.lubaLongPressable(showProgress: true)', '.onLongPressGesture']) {
    const shortcut = 'Text("Hold")' + gesture + ' { archive() }';
    const button = 'Button("Archive") { archive() }';
    assert.deepEqual(auditView(shortcut + '\n' + button).findings, []);
    assert.deepEqual(auditView(shortcut + '\nLuba' + button).findings, []);
    assert.deepEqual(auditView('// ' + shortcut).findings, []);
    for (const source of [
      shortcut, shortcut + '\nButton("Open") { open() }', shortcut + '\nButton("") { archive() }',
      shortcut + '\n.accessibilityAction { archive() }', shortcut + '\n// ' + button,
      shortcut + '\n' + button + '\n    .accessibilityHidden(true)',
      shortcut + '\nButton("Open") { open() }.onDisappear { archive() }',
      shortcut.replace('archive()', 'remove()') + '.onDisappear { archive() }\n' + button,
      shortcut.replace('archive()', 'archive("draft")') + '\n' + button,
      shortcut + '\n' + button.replace('archive()', 'archive("draft")'),
    ]) {
      assert.deepEqual(auditView(source).findings.map(f => f.rule), ['hold-action'], source);
    }
  }
});

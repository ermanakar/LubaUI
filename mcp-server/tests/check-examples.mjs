// Run on a Mac after swift build and npm run build. This test never receives
// end-user input: only reviewed snippets from this checkout go to swiftc.
import { execFileSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { componentsData, primitivesData } from '../dist/tools/lookup.js';
import { generateTheme, themeInput } from '../dist/tools/theme.js';
import { getPattern, patternIndex } from '../dist/tools/patterns.js';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const bin = process.env.LUBA_SWIFT_MODULES || execFileSync('swift', ['build', '--show-bin-path'], {
  cwd: root, encoding: 'utf8',
}).trim();
const modules = existsSync(join(bin, 'Modules')) ? join(bin, 'Modules') : bin;
const target = process.arch === 'arm64' ? 'arm64' : 'x86_64';

function view({ name, example }) {
  // Protocol conformance is a top-level declaration, followed by its use in a view.
  let declaration = '';
  if (name === 'LubaButtonStyling') {
    const split = example.lastIndexOf('\nLubaButton(');
    if (split < 0) throw new Error('Expected LubaButtonStyling declaration and call site');
    declaration = example.slice(0, split);
    example = example.slice(split + 1);
  }
  // Keep the generated fixture small enough to typecheck quickly in CI.
  const declarations = `
    @LubaEnvironment private var luba
    @State private var email = ""
    @State private var notes = ""
    @State private var searchText = ""
    @State private var plan = "free"
    @State private var agreed = false
    @State private var darkMode = false
    @State private var showToast = false
    @State private var showSheet = false
    @State private var rating = 1
    @State private var selectedTab = 0
    @State private var quantity = 1
    @State private var volume = 12.0
    @State private var expanded = false
    @State private var isLoading = true
    func save() {}
    func hideAlert() {}
    func toggle() {}
    func edit() {}
    func delete() {}
    func openDocs() {}
    func doSomething() {}
    func archive() {}
`.trimEnd().split('\n').filter(line => {
    const name = line.match(/(?:var|func) (\w+)/)?.[1];
    return name && new RegExp('\\b' + name + '\\b').test(example);
  }).join('\n');
  return `
${declaration}
struct Example_${name}: View {
${declarations}

    var body: some View {
        #sourceLocation(file: "mcp/${name}.swift", line: 1)
        ${example}
        #sourceLocation()
    }
}
`;
}

const themes = ['rounded', 'minimal', 'editorial'].map((personality, i) => {
  const density = ['compact', 'comfortable', 'spacious'][i];
  const { swift } = generateTheme(themeInput.parse({ accent: '#6750A4', personality, density }));
  return { name: 'Theme_' + personality, example: 'Text("Demo")' + swift };
});
const source = [
  'import SwiftUI\nimport LubaUI',
  ...[...componentsData, ...primitivesData, ...themes].map(view),
  ...patternIndex.map(({ id }) =>
    `#sourceLocation(file: "mcp/${id}.swift", line: 1)\n${getPattern({ id }).source}\n#sourceLocation()`),
].join('\n');
execFileSync('xcrun', ['swiftc', '-typecheck', '-target', target + '-apple-macosx13.0', '-I', modules, '-'], {
  input: source, stdio: ['pipe', 'inherit', 'inherit'],
});
console.log('Swift example checks passed for', componentsData.length, 'components,',
  primitivesData.length, 'primitives,', themes.length, 'themes and', patternIndex.length, 'patterns.');

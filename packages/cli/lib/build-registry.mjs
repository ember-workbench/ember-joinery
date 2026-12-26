#!/usr/bin/env node
// Builds the registry the CLI copies from: every component in @ember-joinery/ember's
// src/components, the -private files they import, and manifest.json, which says what each
// component needs. The package's `build` and `prepack` run it, so the tarball carries the
// source of its own version. The registry is build output (gitignored).
//
//   node lib/build-registry.mjs   from packages/cli: reads ../ember, writes ./registry
//
// manifest.json:
//
//   {
//     "version": "1.2.0",
//     "dependencies": { "@ember-joinery/primitives": "^1.2.0", "lucide": "^0.474.0" },
//     "items": {
//       "dialog": {
//         "files": ["components/dialog.gts", "-private/static-part.gts"],
//         "registryDependencies": ["button", "icon"],   // components it imports
//         "dependencies": ["@ember-joinery/primitives"] // npm packages its files import, and
//                                                       // what primitives takes from the app
//       }
//     }
//   }
//
// Paths are relative to src/, and a copy keeps that layout, so relative imports stay valid.
import { cpSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs'
import { dirname, join, posix, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

/** The package an import specifier names: `@scope/name/sub` → `@scope/name`, `lucide` → `lucide`. */
const packageName = spec =>
  spec
    .split('/')
    .slice(0, spec.startsWith('@') ? 2 : 1)
    .join('/')

/** The specifiers of a module's static imports and re-exports, in either kind of quotes. */
export const imports = source =>
  [
    // Without comments, whose quotes (`it's`) would end a match early. No specifier holds `//`.
    ...source
      .replace(/\/\*[\s\S]*?\*\//g, '')
      .replace(/\/\/[^\n]*/g, '')
      .matchAll(
        /^\s*(?:import|export)\b[^'"]*?\bfrom\s+(['"])([^'"]+)\1|^\s*import\s+(['"])([^'"]+)\3/gm,
      ),
  ].map(match => match[2] ?? match[4])

const PRIMITIVES = '@ember-joinery/primitives'

const readPackage = dir => JSON.parse(readFileSync(join(dir, 'package.json'), 'utf8'))

/**
 * What primitives takes from the app: Switchyard, so that the app loads one copy of it, and
 * @real-enums/core, which is a peer of Switchyard. Ember and Glimmer come with the app.
 */
function primitivesPeers(primitives) {
  const switchyard = Object.entries(primitives.peerDependencies).filter(([name]) =>
    name.startsWith('@switchyard-ts/'),
  )
  return {
    '@real-enums/core': primitives.dependencies['@real-enums/core'],
    ...Object.fromEntries(switchyard),
  }
}

/** The files of one component, with the components and the npm packages that they import. */
function registryItem(name, src, dependencies) {
  const files = []
  const components = new Set()
  const packages = new Set()
  const visitImport = (file, spec) => {
    if (!spec.startsWith('.')) {
      if (dependencies[packageName(spec)]) packages.add(packageName(spec))
      return
    }
    const target = posix.join(posix.dirname(file), spec)
    const component = target.match(/^components\/([^/]+)\.gts$/)?.[1]
    if (!component) visit(target)
    else if (component !== name) components.add(component)
  }
  const visit = file => {
    if (files.includes(file)) return
    files.push(file)
    for (const spec of imports(readFileSync(join(src, file), 'utf8'))) visitImport(file, spec)
  }
  visit(`components/${name}.gts`)
  return {
    files,
    registryDependencies: [...components].sort(),
    dependencies: [...packages].sort(),
  }
}

/** Every component of the package, by its name. */
function registryItems(src, dependencies) {
  const names = readdirSync(join(src, 'components'))
    .filter(name => name.endsWith('.gts'))
    .map(name => name.slice(0, -'.gts'.length))
    .sort()
  const items = {}
  for (const name of names) items[name] = registryItem(name, src, dependencies)
  return items
}

export function buildRegistry({ emberDir, outDir, version }) {
  const src = join(emberDir, 'src')
  const ember = readPackage(emberDir)
  const peers = primitivesPeers(readPackage(join(emberDir, '../primitives')))
  version ??= ember.version

  // The npm packages a copy may import: the ones @ember-joinery/ember itself depends on.
  // Ember, Glimmer and Glint come with the app.
  const dependencies = {}
  for (const [name, range] of Object.entries(ember.dependencies)) {
    dependencies[name] = name.startsWith('@ember-joinery/') ? `^${version}` : range
  }

  const items = registryItems(src, dependencies)
  Object.assign(dependencies, peers)
  for (const item of Object.values(items))
    if (item.dependencies.includes(PRIMITIVES))
      item.dependencies = [...item.dependencies, ...Object.keys(peers)].sort()
  const used = new Set(Object.values(items).flatMap(item => item.dependencies))
  const manifest = {
    version,
    dependencies: Object.fromEntries(
      Object.entries(dependencies).filter(([name]) => used.has(name)),
    ),
    items,
  }

  rmSync(outDir, { recursive: true, force: true })
  for (const file of new Set(Object.values(items).flatMap(item => item.files))) {
    mkdirSync(dirname(join(outDir, 'files', file)), { recursive: true })
    cpSync(join(src, file), join(outDir, 'files', file))
  }
  writeFileSync(join(outDir, 'manifest.json'), `${JSON.stringify(manifest, null, 2)}\n`)
  return manifest
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const pkg = resolve(dirname(fileURLToPath(import.meta.url)), '..')
  const { version } = readPackage(pkg)
  buildRegistry({ emberDir: join(pkg, '../ember'), outDir: join(pkg, 'registry'), version })
}

// @ember-joinery/skills: the installer writes each shipped file, and the skill names only the
// packages, exports and guide pages that exist.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { existsSync, mkdtempSync, readdirSync, readFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join, relative } from 'node:path'

import { barrelDirs, namedExports, renderBarrel, walkModules } from './gen-barrels.mjs'
import { ROOT } from './legal-files.mjs'
import { install } from '../packages/skills/lib/install.mjs'

const SCOPE = '@ember-joinery'
const GUIDE = 'https://ember-workbench.dev/ember-joinery/guide/'
const assets = join(ROOT, 'packages/skills/assets')

const files = dir =>
  readdirSync(dir, { withFileTypes: true }).flatMap(e =>
    e.isDirectory() ? files(join(dir, e.name)) : [join(dir, e.name)],
  )
const skills = readdirSync(join(assets, 'skills'))
const read = skill => readFileSync(join(assets, 'skills', skill, 'SKILL.md'), 'utf8')
const all = files(assets)
  .map(f => readFileSync(f, 'utf8'))
  .join('\n')

/** The directory of each package of the repo, by its name. */
const packages = new Map(
  readdirSync(join(ROOT, 'packages')).map(dir => [
    JSON.parse(readFileSync(join(ROOT, 'packages', dir, 'package.json'), 'utf8')).name,
    dir,
  ]),
)

/** The names that the barrels of a package export (the barrels are generated, not in git). */
const exportsOf = dir => {
  const names = new Set()
  for (const barrel of barrelDirs(join(ROOT, 'packages', dir))) {
    for (const name of namedExports(renderBarrel(barrel))) names.add(name)
    for (const module of walkModules(barrel)) {
      for (const name of namedExports(readFileSync(module, 'utf8'))) names.add(name)
    }
  }
  return names
}

test('install writes each shipped file into .claude, and reports what it wrote', () => {
  const repo = mkdtempSync(join(tmpdir(), 'skills-'))
  const written = install(repo).map(f => relative(repo, f))
  assert.deepEqual(
    written.sort(),
    files(assets)
      .map(f => join('.claude', relative(assets, f)))
      .sort(),
  )
  for (const f of written) assert.ok(existsSync(join(repo, f)), f)
})

test('install with dryRun writes nothing', () => {
  const repo = mkdtempSync(join(tmpdir(), 'skills-'))
  assert.ok(install(repo, { dryRun: true }).length > 0)
  assert.equal(existsSync(join(repo, '.claude')), false)
})

for (const skill of skills) {
  test(`the ${skill} skill has valid front matter`, () => {
    const match = /^---\nname: ([^\n]+)\ndescription: ([^\n]+)\n---\n/.exec(read(skill))
    assert.ok(match, skill)
    const [, name, description] = match
    assert.equal(name, skill)
    assert.ok(description.length <= 1024)
    assert.match(description, /\bUse when\b/)
  })
}

test('the shipped text names only packages that exist', () => {
  const named = [...all.matchAll(new RegExp(`${SCOPE}/([a-z][a-z0-9-]*)`, 'g'))]
  assert.ok(named.length > 3)
  for (const [text] of named) assert.ok(packages.has(text), text)
})

test('the shipped text imports only names that the package exports', () => {
  const imports = [
    ...all.matchAll(
      new RegExp(`import\\s+(?:type\\s+)?\\{([^}]+)\\}\\s+from\\s+'(${SCOPE}/[\\w-]+)'`, 'g'),
    ),
  ]
  assert.ok(imports.length > 1)
  for (const [, names, name] of imports) {
    const exported = exportsOf(packages.get(name))
    for (const raw of names.split(',')) {
      const id = raw.replace(/^\s*type\s+/, '').trim()
      if (id) assert.ok(exported.has(id), `${id} from ${name}`)
    }
  }
})

test('the shipped text links only to guide pages that exist', () => {
  assert.ok(all.includes(GUIDE))
  const pages = [
    ...all.matchAll(new RegExp(`${GUIDE.replace(/[.\\/]/g, '\\$&')}([\\w/-]+\\.md)`, 'g')),
  ]
  assert.ok(pages.length > 0)
  for (const [url, page] of pages) {
    assert.ok(existsSync(join(ROOT, 'docs-app/app/templates', page)), url)
  }
})

test('the shipped text teaches the Workbench rules: harness tests with should, Joinery UI, Real Enums', () => {
  for (const text of ['.should.', '@harnessed-ts/should', '@ember-joinery/', '@real-enums/core']) {
    assert.ok(all.includes(text), text)
  }
})

test('the shipped text has no assertion other than the matchers, and no suppression', () => {
  assert.doesNotMatch(all, /\bassert\.|\bexpect\(|@ts-ignore|@ts-expect-error|eslint-disable/)
})

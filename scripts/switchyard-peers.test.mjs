// An app must load one copy of Switchyard. Two copies of @switchyard-ts/ember each register a test
// waiter with the same name, and `settled()` then misses the timers of one copy. Thus Joinery takes
// Switchyard from the app, as a peer (ember-workbench/switchyard#46).
import { describe, it } from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync, readdirSync, realpathSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const SWITCHYARD = ['@switchyard-ts/core', '@switchyard-ts/ember']
const PRIMITIVES = '@ember-joinery/primitives'

const read = dir => ({
  dir,
  ...JSON.parse(readFileSync(join(root, dir, 'package.json'), 'utf8')),
})
const folders = dir => readdirSync(join(root, dir)).map(name => read(join(dir, name)))

const packages = folders('packages')
const apps = [...folders('examples'), read('test-app'), read('docs-app')]
const primitives = packages.find(p => p.name === PRIMITIVES)
/** Primitives, and each package that brings it into an app. */
const users = packages.filter(p => p === primitives || p.dependencies?.[PRIMITIVES])

describe('Switchyard is a peer', () => {
  for (const p of packages) {
    it(`${p.name} does not install its own copy`, () => {
      for (const name of SWITCHYARD) assert.equal(p.dependencies?.[name], undefined, name)
    })
  }

  for (const p of users) {
    it(`${p.name} asks the app for it, with the range of primitives`, () => {
      for (const name of SWITCHYARD) {
        assert.ok(p.peerDependencies[name], `${name} is not a peer`)
        assert.equal(p.peerDependencies[name], primitives.peerDependencies[name])
        assert.equal(p.peerDependenciesMeta?.[name], undefined, `${name} is not optional`)
        assert.ok(p.devDependencies[name], `${name} is not a dev dependency`)
      }
    })

    it(`the README of ${p.name} installs it`, () => {
      const readme = readFileSync(join(root, p.dir, 'README.md'), 'utf8')
      const install = readme.match(/^(?:npm install|pnpm add) (?:.|\\\n)*$/m)?.[0] ?? ''
      for (const name of [...SWITCHYARD, '@real-enums/core'])
        assert.ok(install.split(/\s+/).includes(name), `${name} is not in: ${install}`)
    })
  }
})

describe('an app with Joinery and Switchyard has one copy', () => {
  for (const app of apps) {
    it(app.name, () => {
      const copy = (dir, name) => realpathSync(join(root, dir, 'node_modules', name))
      for (const name of SWITCHYARD) {
        const own = copy(app.dir, name)
        for (const p of users) assert.equal(copy(p.dir, name), own, `${p.name} has another ${name}`)
      }
    })
  }
})

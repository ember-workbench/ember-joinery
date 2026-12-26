// The layout math of the resizable panels in @ember-joinery/primitives, case by case: a move of
// each handle, for each trigger, and the validation of a layout. The expected results are in
// fixtures/primitives-panels.json. To write them again after a change that is meant to move them:
//
//   UPDATE=1 node --test scripts/primitives-panels.test.mjs
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const here = dirname(fileURLToPath(import.meta.url))
const src = process.env.PRIMITIVES_SRC ?? join(here, '../packages/primitives/src')
const layout = await import(pathToFileURL(resolve(src, 'resizable/layout.ts')).href)

const plain = {
  minSize: 10,
  maxSize: 100,
  collapsible: false,
  collapsedSize: 0,
  collapsedThreshold: undefined,
  defaultSize: undefined,
  disabled: false,
}
const collapsible = { ...plain, minSize: 20, collapsible: true, collapsedSize: 4 }

/** Groups of three panels, by what is special in them. */
const GROUPS = {
  plain: [plain, plain, plain],
  'a collapsible first': [collapsible, plain, plain],
  'a collapsible last, with a threshold': [plain, plain, { ...collapsible, collapsedThreshold: 3 }],
  'a maximum in the middle': [plain, { ...plain, maxSize: 45 }, plain],
  'a disabled one in the middle': [plain, { ...plain, disabled: true }, plain],
}
const LAYOUTS = [
  [30, 40, 30],
  [4, 40, 56],
  [20, 76, 4],
  [60, 20, 20],
]

const rounded = sizes => sizes.map(size => Math.round(size * 1000) / 1000).join(' ')

test('each move of a handle gives the panels these sizes', () => {
  const seen = {}
  for (const [name, constraints] of Object.entries(GROUPS)) {
    for (const start of LAYOUTS) {
      const initial = layout.validateLayout(start, constraints)
      seen[`${name}, ${rounded(start)}, valid`] = rounded(initial)
      for (const trigger of ['keyboard', 'pointer', 'imperative']) {
        for (const pivot of [
          [0, 1],
          [1, 2],
        ]) {
          seen[`${name}, ${rounded(start)}, ${trigger} at ${pivot[0]}`] = [
            -100, -30, -10, -8, -5, -1, 1, 5, 8, 10, 30, 100,
          ]
            .map(delta => {
              const move = { delta, initial, previous: initial, constraints, pivot, trigger }
              return rounded(layout.adjustLayout(move))
            })
            .join(' | ')
        }
      }
    }
  }
  const file = join(here, 'fixtures/primitives-panels.json')
  if (process.env.UPDATE) {
    mkdirSync(dirname(file), { recursive: true })
    writeFileSync(file, `${JSON.stringify(seen, null, 2)}\n`)
  }
  assert.deepEqual(seen, JSON.parse(readFileSync(file, 'utf8')))
})

test('new panels take their size, or share what is left', () => {
  const asked = { ...plain, defaultSize: 25 }
  const { layoutWithNew } = layout
  assert.deepEqual(layoutWithNew([60, undefined], [plain, plain]), [60, 40])
  assert.deepEqual(layoutWithNew([60, undefined], [plain, asked]), [60, 25])
  assert.deepEqual(layoutWithNew([50, undefined, undefined], [plain, asked, plain]), [50, 25, 25])
  assert.deepEqual(
    layoutWithNew([50, 50, undefined, undefined], Array(4).fill(plain)),
    [50, 50, 25, 25],
  )
})

test('panels that keep their pixels take the same space in a wider group', () => {
  const { layoutKeepingPixels } = layout
  assert.deepEqual(layoutKeepingPixels([20, 80], [true, false], 500, 1000), [10, 90])
  assert.deepEqual(layoutKeepingPixels([20, 20, 60], [false, true, false], 1000, 500), [15, 40, 45])
  assert.deepEqual(layoutKeepingPixels([50, 50], [true, true], 500, 1000), [25, 25])
})

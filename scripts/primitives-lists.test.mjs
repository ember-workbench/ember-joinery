// How well a search matches an item of a Command in @ember-joinery/primitives, case by case. The
// expected scores are in fixtures/primitives-lists.json. To write them again after a change that
// is meant to move them:
//
//   UPDATE=1 node --test scripts/primitives-lists.test.mjs
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const here = dirname(fileURLToPath(import.meta.url))
const src = process.env.PRIMITIVES_SRC ?? join(here, '../packages/primitives/src')
const { commandScore } = await import(pathToFileURL(resolve(src, '-private/command-score.ts')).href)

const TEXTS = [
  'Calendar',
  'Search Emoji',
  'Calculator',
  'src/components/command.gts',
  'src/index',
  'cut-and-paste',
  'New File… (Ctrl+N)',
  'Log out',
  'HTML5 #canvas & "SVG"',
  'aab bba  abab',
  'the',
  '',
]
const SEARCHES = [
  '',
  'c',
  'ca',
  'cal',
  'CAL',
  'se em',
  'sem',
  'teh',
  'eht',
  'src',
  'sc',
  'sci',
  'index',
  'co gts',
]
SEARCHES.push(
  'cnp',
  'cut p',
  'cut-p',
  'nf',
  'n f',
  'lo',
  'log',
  'out',
  'aa',
  'ab',
  'ba',
  'bb',
  'abab',
  'svg',
  'zz',
)
const ALIASES = [undefined, [], ['time'], ['sum', 'math-c']]

test('each search scores each text as cmdk does', () => {
  const seen = {}
  for (const text of TEXTS) {
    for (const aliases of ALIASES) {
      seen[`${text} | ${aliases}`] = SEARCHES.map(search => commandScore(text, search, aliases))
    }
  }
  const file = join(here, 'fixtures/primitives-lists.json')
  if (process.env.UPDATE) {
    mkdirSync(dirname(file), { recursive: true })
    writeFileSync(file, `${JSON.stringify(seen, null, 2)}\n`)
  }
  assert.deepEqual(seen, JSON.parse(readFileSync(file, 'utf8')))
})

test('a search with İ, which is two characters in lower case, has a score', () => {
  for (const [text, search] of [
    ['İi', 'İii'],
    ['İ-b', 'İbB'],
    ['İzmir', 'İzz'],
  ]) {
    const score = commandScore(text, search)
    assert.ok(score >= 0 && score <= 1, `${text} for ${search}: ${score}`)
  }
})

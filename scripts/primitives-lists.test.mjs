// How well a search matches an item of a Command in @ember-joinery/primitives.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const here = dirname(fileURLToPath(import.meta.url))
const src = process.env.PRIMITIVES_SRC ?? join(here, '../packages/primitives/src')
const { commandScore } = await import(pathToFileURL(resolve(src, '-private/command-score.ts')).href)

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

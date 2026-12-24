// The site's footer and the guide's footer come from the shared Ember Workbench footer kit
// (scripts/workbench-footer/, settings in workbench-footer.json). Run with
// `node --test scripts/*.test.mjs`. When this fails, run `node scripts/workbench-footer/footer.mjs`.
import assert from 'node:assert/strict'
import { describe, it } from 'node:test'
import { fileURLToPath } from 'node:url'
import { check } from './workbench-footer/footer.mjs'

const root = fileURLToPath(new URL('..', import.meta.url))

describe('the Ember Workbench footer', () => {
  it('is current on each page and in the guide', () => {
    assert.deepEqual(check(root), [])
  })
})

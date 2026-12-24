import { test } from 'node:test'
import assert from 'node:assert/strict'
import { existsSync } from 'node:fs'
import {
  DIST,
  LIMIT,
  UPSTREAM_SHAPE_GZIP,
  hasDevelopmentCode,
  productionSize,
} from './data-table-size.mjs'

test('the template form adds at most 3 KB gzip to @ember-joinery/data-table', async () => {
  assert.ok(existsSync(DIST), `${DIST} is missing: run pnpm build first`)
  assert.ok(hasDevelopmentCode(), 'the build keeps the development checks for the app to remove')
  const size = await productionSize()
  const added = size - UPSTREAM_SHAPE_GZIP
  console.log(
    `@ember-joinery/data-table: ${size} B gzip; the upstream shape alone ${UPSTREAM_SHAPE_GZIP} B; the template form adds ${added} B (limit ${LIMIT} B)`,
  )
  assert.ok(added <= LIMIT, `the template form adds ${added} B gzip, more than ${LIMIT} B`)
})

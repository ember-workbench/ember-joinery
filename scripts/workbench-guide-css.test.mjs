// The shared look of the guides, as docs-app/workbench-guide-css.mjs puts it in this guide. Run
// with `node --test scripts/*.test.mjs`.
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { it } from 'node:test'
import { scopedGuide } from '../docs-app/workbench-guide-css.mjs'

const sheet = readFileSync(
  new URL('../docs-app/app/styles/workbench-guide.css', import.meta.url),
  'utf8',
)

it("puts the kit's sheet in the guide's layer, and stops it at each preview", () => {
  const css = scopedGuide(sheet)
  assert.ok(css.startsWith('@layer guide {\n@scope (:root) to (.guide-stage) {'))
  // The colours are on the root of the scope, which only `:scope` matches.
  assert.match(css, /^:scope:not\(\.light\) \{/m)
  const rules = css.slice(css.indexOf('{', css.indexOf('@scope')))
  assert.doesNotMatch(rules.replace(/\/\*[\s\S]*?\*\//g, ''), /:root|^html\b/m)
})

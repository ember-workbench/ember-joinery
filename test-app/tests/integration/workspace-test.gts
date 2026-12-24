import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import * as primitives from '@ember-joinery/primitives'
import * as ember from '@ember-joinery/ember'
import * as testSupport from '@ember-joinery/test-support'
import { the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** Every cascade layer the page's style sheets declare. */
function declaredLayers(): string[] {
  const layers: string[] = []
  const visit = (rules: CSSRuleList) => {
    for (const rule of Array.from(rules)) {
      if (rule instanceof CSSLayerStatementRule) layers.push(...rule.nameList)
      else if (rule instanceof CSSLayerBlockRule) {
        layers.push(rule.name)
        visit(rule.cssRules)
      }
    }
  }
  for (const sheet of Array.from(document.styleSheets)) visit(sheet.cssRules)
  return layers
}

module('Integration | workspace', function (hooks) {
  setupRenderingTest(hooks)

  test('the packages build and load', async function () {
    // @ember-joinery/primitives
    await the(typeof primitives).should.equal('object')
    // @ember-joinery/ember
    await the(typeof ember).should.equal('object')
    // @ember-joinery/test-support
    await the(typeof testSupport).should.equal('object')
  })

  test('joinery.css is built and loaded, declaring the joinery layer', async function () {
    // the joinery cascade layer exists
    await the(declaredLayers()).should.include('joinery')
  })

  test('the anchor-fallback flag reaches the page when the build sets it', async function () {
    const forced = import.meta.env.JOINERY_ANCHOR_FALLBACK === '1'
    // CSS anchor positioning is forced off only when the build sets the flag
    await the(globalThis.JOINERY_ANCHOR_FALLBACK === true).should.equal(forced)
  })

  test('a rendered template passes the axe audit', async function () {
    await render(
      <template>
        <main>
          <h1 data-test-heading>Joinery</h1>
        </main>
      </template>,
    )
    await new FixtureHarness('heading').textOf().should.equal('Joinery')
    await a11yAudit()
  })
})

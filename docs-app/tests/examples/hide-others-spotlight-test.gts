import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import HideOthersSpotlight from 'docs-app/examples/hide-others-spotlight'
import { SpotlightHarness } from 'docs-app/tests/helpers/harnesses/examples/hide-others-spotlight'

module('Example | hide-others-spotlight', function (hooks) {
  setupRenderingTest(hooks)

  test('the spotlit card is the only thing left to use', async function () {
    await render(<template><HideOthersSpotlight /></template>)
    const spotlight = new SpotlightHarness()
    await spotlight.press('Billing')

    await spotlight.attributeOf(spotlight.card('Profile'), 'inert').should.not.be.null()
    await spotlight.attributeOf(spotlight.card('Security'), 'inert').should.not.be.null()
    await spotlight.attributeOf(spotlight.card('Billing'), 'inert').should.be.null()
    await a11yAudit()

    await spotlight.press('Billing')
    // Done puts it back
    await spotlight.attributeOf(spotlight.card('Profile'), 'inert').should.be.null()
    await a11yAudit()
  })
})

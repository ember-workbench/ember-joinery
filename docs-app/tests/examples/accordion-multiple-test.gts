import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AccordionHarness } from '@ember-joinery/test-support'
import AccordionMultiple from 'docs-app/examples/accordion-multiple'

module('Example | accordion-multiple', function (hooks) {
  setupRenderingTest(hooks)

  test('several items open at once', async function () {
    await render(<template><AccordionMultiple /></template>)
    const settings = new AccordionHarness()
    await settings
      .read('titles')
      .should.eql(['Notification Settings', 'Privacy & Security', 'Billing & Subscription'])
    await settings.read('openValues').should.eql(['notifications'])

    await settings.open('billing')
    // both stay open
    await settings.read('openValues').should.eql(['notifications', 'billing'])
    await settings.close('notifications')
    await settings.read('openValues').should.eql(['billing'])
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertHarness, the } from '@ember-joinery/test-support'
import AlertDemo from 'docs-app/examples/alert-demo'

module('Example | alert-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('two alerts, each with an icon beside its title and description', async function () {
    await render(<template><AlertDemo /></template>)
    const [payment, feature] = AlertHarness.findAll()
    await payment!.read('title').should.equal('Payment successful')
    await payment!
      .read('description')
      .should.equal(
        'Your payment of $29.99 has been processed. A receipt has been sent to your email address.',
      )
    await feature!.read('title').should.equal('New feature available')
    for (const alert of [payment!, feature!]) {
      await alert.read('variant').should.equal('default')
      await alert.read('role').should.equal('alert')
      await alert.read('hasIcon').should.be.true()
      // the title sits beside the icon
      await the(await alert.styleOf(alert.part('title'), 'grid-column-start')).should.equal('2')
    }
    await a11yAudit()
  })
})

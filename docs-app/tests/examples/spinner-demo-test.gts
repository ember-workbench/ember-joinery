import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ItemHarness, SpinnerHarness } from '@ember-joinery/test-support'
import SpinnerDemo from 'docs-app/examples/spinner-demo'

module('Example | spinner-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a payment processing, in a muted item', async function () {
    await render(<template><SpinnerDemo /></template>)
    const item = new ItemHarness()
    await item.read('variant').should.equal('muted')
    await item.read('title').should.equal('Processing payment...')
    await item.read('text').should.equal('Processing payment... $100.00')
    const spinner = item.find(SpinnerHarness)
    await spinner.read('label').should.equal('Loading')
    await spinner.read('role').should.equal('status')
    // [--radius:1rem] rounds it more
    await item.styleOf('element', 'border-top-left-radius').should.equal('16px')
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import ServiceCounter from 'docs-app/examples/service-counter'
import { ShopHarness } from 'docs-app/tests/helpers/harnesses/examples/service-counter'

module('Example | service-counter', function (hooks) {
  setupRenderingTest(hooks)

  test('both buttons add to the one cart', async function () {
    await render(<template><ServiceCounter /></template>)
    const shop = new ShopHarness()
    await shop.read('count').should.equal(0)

    await shop.add('a lamp')
    await shop.add('a chair')
    // two components, one cart
    await shop.read('count').should.equal(2)
    await a11yAudit()
  })

  test('each test gets its own cart', async function () {
    await render(<template><ServiceCounter /></template>)
    // nothing carried over from the last test
    await new ShopHarness().read('count').should.equal(0)
    await a11yAudit()
  })
})

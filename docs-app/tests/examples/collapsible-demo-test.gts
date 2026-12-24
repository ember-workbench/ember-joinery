import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, CollapsibleHarness } from '@ember-joinery/test-support'
import CollapsibleDemo from 'docs-app/examples/collapsible-demo'

module('Example | collapsible-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('an icon button shows and hides the order details', async function () {
    await render(<template><CollapsibleDemo /></template>)
    const order = new CollapsibleHarness()
    const toggle = order.find(ButtonHarness)

    // the ghost icon Button is the trigger
    await order.read('trigger').should.equal(toggle.element)
    await toggle.read('variant').should.equal('ghost')
    await toggle.read('size').should.equal('icon')
    // named by its hidden text
    await toggle.read('label').should.equal('Toggle details')
    await order.read('isOpen').should.be.false()
    // the details start hidden
    await order.read('isShown').should.be.false()
    await order.textOf().should.include('Status')
    await order.textOf().should.include('Shipped')

    await order.open()
    await order.read('isOpen').should.be.true()
    await order
      .read('text')
      .should.equal('Shipping address 100 Market St, San Francisco Items 2x Studio Headphones')

    await toggle.click()
    // the same button hides them again
    await order.read('isShown').should.be.false()
    await a11yAudit()
  })
})

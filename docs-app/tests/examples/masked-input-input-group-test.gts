import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputGroupHarness, InputHarness } from '@ember-joinery/test-support'
import MaskedInputInputGroup from 'docs-app/examples/masked-input-input-group'

module('Example | masked-input-input-group', function (hooks) {
  setupRenderingTest(hooks)

  test("the maskito modifier masks an Input Group's own inputs", async function () {
    await render(<template><MaskedInputInputGroup /></template>)
    const card = new InputHarness('card')
    const expiry = new InputHarness('expiry')

    await card.read('label').should.equal('Card number')
    await card.fillIn('4242424242424242')
    await card.read('value').should.equal('4242 4242 4242 4242')
    const [group] = InputGroupHarness.findAll()
    // it is the group’s control
    await group!.read('control').should.equal(card.control)

    await expiry.fillIn('0929')
    // a month and a year, mm/yy
    await expiry.read('value').should.equal('09/29')
    await a11yAudit()
  })
})

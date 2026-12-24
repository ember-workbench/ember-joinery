import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, InputHarness, SelectHarness, the } from '@ember-joinery/test-support'
import FieldDemo from 'docs-app/examples/field-demo'
import { FieldSet } from 'docs-app/tests/helpers/harnesses/examples/field-demo'

module('Example | field-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a payment form: card, expiry month and year, billing address and comments', async function () {
    await render(<template><FieldDemo /></template>)
    const sets = new FieldSet()
    const [payment, billing] = sets.siblings
    await sets.textOf(payment!).should.include('Payment Method')
    await sets.textOf(billing!).should.include('Billing Address')

    const month = new SelectHarness({ index: 0 })
    const year = new SelectHarness({ index: 1 })
    await month.read('label').should.equal('Month')
    await month.read('valueText').should.equal('MM')
    await year.read('label').should.equal('Year')
    await year.read('valueText').should.equal('YYYY')
    const cvv = new InputHarness({ index: 2 })
    // each select fills its grid column, as the CVV input does
    const trigger = parseFloat(await month.styleOf('trigger', 'width'))
    const input = parseFloat(await cvv.styleOf('element', 'width'))
    await the(Math.round(trigger)).should.equal(Math.round(input))

    await month.open()
    await month.read('optionTexts').should.have.length(12)
    await a11yAudit()
    await month.pressOption('07')
    await month.read('valueText').should.equal('07')
    await year.open()
    await year.read('optionTexts').should.eql(['2024', '2025', '2026', '2027', '2028', '2029'])
    await year.pressOption('2027')
    await year.read('valueText').should.equal('2027')

    const sameAsShipping = new CheckboxHarness()
    await sameAsShipping.read('isChecked').should.be.true()
    await sameAsShipping.read('label').should.equal('Same as shipping address')
    await a11yAudit()
  })
})

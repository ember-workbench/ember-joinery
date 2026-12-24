import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, InputHarness, SelectHarness, the } from '@ember-joinery/test-support'
import FieldRtl from 'docs-app/examples/field-rtl'

module('Example | field-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('the payment form in Arabic, right to left, with its month and year selects', async function () {
    await render(<template><FieldRtl /></template>)
    const month = new SelectHarness({ index: 0 })
    const year = new SelectHarness({ index: 1 })
    await month.read('label').should.equal('الشهر')
    await year.read('label').should.equal('السنة')
    // nothing chosen, and no placeholder, as upstream
    await month.read('valueText').should.equal('')

    const name = new InputHarness({ index: 0 })
    const monthBox = await month.boxOf('trigger')
    const nameBox = await name.boxOf()
    // the month comes first, at the right
    await the(Math.abs(monthBox.right - nameBox.right) <= 1).should.be.true()

    await month.open()
    await month.attributeOf('content', 'dir').should.equal('rtl')
    await the(month.optionTexts[0]).should.equal('ش.ش')
    await the(month.optionTexts[7]).should.equal('٠٧')
    await a11yAudit()
    await month.pressOption('07')
    await month.read('valueText').should.equal('٠٧')
    await year.open()
    await year.pressOption('2028')
    await year.read('valueText').should.equal('2028')

    const sameAsShipping = new CheckboxHarness()
    await sameAsShipping.read('isChecked').should.be.true()
    await sameAsShipping.read('label').should.equal('نفس عنوان الشحن')
    await a11yAudit()
  })
})

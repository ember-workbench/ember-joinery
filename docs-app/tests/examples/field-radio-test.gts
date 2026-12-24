import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldSetHarness, LabelHarness, RadioGroupHarness, tab } from '@ember-joinery/test-support'
import FieldRadio from 'docs-app/examples/field-radio'

module('Example | field-radio', function (hooks) {
  setupRenderingTest(hooks)

  test('three plans, monthly chosen; a label or the arrow keys choose another', async function () {
    await render(<template><FieldRadio /></template>)
    const set = new FieldSetHarness()
    const plan = new RadioGroupHarness()

    await set.read('legend').should.equal('Subscription Plan')
    await set.read('legendVariant').should.equal('label')
    await set
      .read('description')
      .should.equal('Yearly and lifetime plans offer significant savings.')
    // each item, in its field
    await plan.read('options').should.eql(['monthly', 'yearly', 'lifetime'])
    await plan.read('value').should.equal('monthly')
    await plan.read('labelOf', 'yearly').should.equal('Yearly ($99.99/year)')

    await tab()
    await plan.read('focused').should.equal('monthly')
    await plan.press('ArrowDown')
    await plan.read('value').should.equal('yearly')

    await set.findAll(LabelHarness).at(-1)!.click()
    await plan.read('value').should.equal('lifetime')
    await a11yAudit()
  })
})

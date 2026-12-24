import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldSetHarness, RadioGroupHarness, tab } from '@ember-joinery/test-support'
import RadioGroupFieldset from 'docs-app/examples/radio-group-fieldset'

module('Example | radio-group-fieldset', function (hooks) {
  setupRenderingTest(hooks)

  test('a radio group under a field set legend', async function () {
    await render(<template><RadioGroupFieldset /></template>)
    const set = new FieldSetHarness()
    const plan = new RadioGroupHarness()

    await set.read('legend').should.equal('Subscription Plan')
    await set
      .read('description')
      .should.equal('Yearly and lifetime plans offer significant savings.')
    await plan.read('value').should.equal('monthly')
    await plan.read('labelOf', 'lifetime').should.equal('Lifetime ($299.99)')
    // has-[>[data-slot=radio-group]]:gap-3
    await set.styleOf('element', 'row-gap').should.equal('12px')
    await tab()
    await plan.press('ArrowDown')
    await plan.read('value').should.equal('yearly')
    await a11yAudit()
  })
})

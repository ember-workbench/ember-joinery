import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, LabelHarness, RadioGroupHarness, the } from '@ember-joinery/test-support'
import RadioGroupChoiceCard from 'docs-app/examples/radio-group-choice-card'

module('Example | radio-group-choice-card', function (hooks) {
  setupRenderingTest(hooks)

  test('three plan cards; a press on a card chooses its plan', async function () {
    await render(<template><RadioGroupChoiceCard /></template>)
    const plan = new RadioGroupHarness()
    const cards = LabelHarness.findAll()

    await plan.read('options').should.eql(['plus', 'pro', 'enterprise'])
    await plan.read('value').should.equal('plus')
    await the(FieldHarness.findAll().map(field => field.label)).should.eql([
      'Plus',
      'Pro',
      'Enterprise',
    ])
    await plan.read('labelOf', 'pro').should.equal('Pro')
    const chosen = await cards[0]!.styleOf('element', 'background-color')
    await cards[1]!.styleOf('element', 'background-color').should.not.equal(chosen)
    await cards[2]!.click()
    await plan.read('value').should.equal('enterprise')
    await a11yAudit()
  })
})

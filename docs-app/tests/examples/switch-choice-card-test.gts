import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, LabelHarness, SwitchHarness } from '@ember-joinery/test-support'
import SwitchChoiceCard from 'docs-app/examples/switch-choice-card'

module('Example | switch-choice-card', function (hooks) {
  setupRenderingTest(hooks)

  test('two cards, each a field inside its label; the checked one is tinted', async function () {
    await render(<template><SwitchChoiceCard /></template>)
    const [share, notifications] = FieldHarness.findAll()
    const [shareCard, notificationsCard] = LabelHarness.findAll()

    await share!.find(SwitchHarness).read('label').should.equal('Share across devices')
    await share!.find(SwitchHarness).read('isChecked').should.be.false()
    await notifications!.find(SwitchHarness).read('isChecked').should.be.true()
    // has-data-checked:bg-primary/5
    await shareCard!
      .styleOf('element', 'background-color')
      .should.not.equal(await notificationsCard!.styleOf('element', 'background-color'))
    await share!.locate(share!.part('description')).click()
    // a press on the card turns it on
    await share!.find(SwitchHarness).read('isChecked').should.be.true()
    await a11yAudit()
  })
})

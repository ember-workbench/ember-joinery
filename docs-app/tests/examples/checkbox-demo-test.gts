import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, FieldHarness, LabelHarness } from '@ember-joinery/test-support'
import CheckboxDemo from 'docs-app/examples/checkbox-demo'

module('Example | checkbox-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('four checkboxes in fields: plain, described, disabled, and a card', async function () {
    await render(<template><CheckboxDemo /></template>)
    const [terms, described, disabled, card] = FieldHarness.findAll()

    await terms!.find(CheckboxHarness).read('label').should.equal('Accept terms and conditions')
    await terms!.find(CheckboxHarness).read('isChecked').should.be.false()
    await terms!.find(LabelHarness).click()
    // a press on the label checks it
    await terms!.find(CheckboxHarness).read('isChecked').should.be.true()

    await described!.find(CheckboxHarness).read('isChecked').should.be.true()
    await described!
      .read('description')
      .should.equal('By clicking this checkbox, you agree to the terms.')

    await disabled!.read('isDisabled').should.be.true()
    await disabled!.find(CheckboxHarness).read('isDisabled').should.be.true()
    // its label dims
    await disabled!.styleOf('labelElement', 'opacity').should.equal('0.5')

    const notifications = card!.find(CheckboxHarness)
    await card!.read('label').should.equal('Enable notifications')
    await notifications.read('label').should.equal('Enable notifications')
    await notifications.read('isChecked').should.be.false()
    await card!.locate(card!.part('description')).click()
    // a press anywhere on the card checks it
    await notifications.read('isChecked').should.be.true()
    await a11yAudit()
  })
})

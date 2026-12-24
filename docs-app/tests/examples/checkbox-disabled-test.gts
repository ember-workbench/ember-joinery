import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, FieldHarness, LabelHarness } from '@ember-joinery/test-support'
import CheckboxDisabled from 'docs-app/examples/checkbox-disabled'

module('Example | checkbox-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('a disabled checkbox, its field dimmed', async function () {
    await render(<template><CheckboxDisabled /></template>)
    const field = new FieldHarness()
    const notifications = field.find(CheckboxHarness)

    await field.read('isDisabled').should.be.true()
    await notifications.read('isDisabled').should.be.true()
    await field.styleOf('labelElement', 'opacity').should.equal('0.5')
    await notifications.styleOf('element', 'opacity').should.equal('0.5')
    await field.find(LabelHarness).click()
    // a press on its label changes nothing
    await notifications.read('isChecked').should.be.false()
    await a11yAudit()
  })
})

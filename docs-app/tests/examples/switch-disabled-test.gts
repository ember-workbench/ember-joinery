import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, LabelHarness, SwitchHarness } from '@ember-joinery/test-support'
import SwitchDisabled from 'docs-app/examples/switch-disabled'

module('Example | switch-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('a disabled switch, its label dimmed', async function () {
    await render(<template><SwitchDisabled /></template>)
    const field = new FieldHarness()
    const toggle = field.find(SwitchHarness)

    await toggle.read('isDisabled').should.be.true()
    await field.read('isDisabled').should.be.true()
    await field.styleOf('labelElement', 'opacity').should.equal('0.5')
    await field.find(LabelHarness).click()
    await toggle.read('isChecked').should.be.false()
    await a11yAudit()
  })
})

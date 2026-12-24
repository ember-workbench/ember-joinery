import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, RadioGroupHarness, tab } from '@ember-joinery/test-support'
import RadioGroupDisabled from 'docs-app/examples/radio-group-disabled'

module('Example | radio-group-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('a disabled choice, dimmed, which the arrow keys pass over', async function () {
    await render(<template><RadioGroupDisabled /></template>)
    const group = new RadioGroupHarness()
    const [disabled] = FieldHarness.findAll()

    await group.read('isItemDisabled', 'option1').should.be.true()
    await disabled!.read('isDisabled').should.be.true()
    await disabled!.styleOf('labelElement', 'opacity').should.equal('0.5')
    await group.read('value').should.equal('option2')
    await tab()
    await group.press('ArrowDown')
    await group.press('ArrowDown')
    // round past the disabled one
    await group.read('value').should.equal('option2')
    await a11yAudit()
  })
})

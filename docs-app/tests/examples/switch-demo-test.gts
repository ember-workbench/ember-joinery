import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { LabelHarness, SwitchHarness } from '@ember-joinery/test-support'
import SwitchDemo from 'docs-app/examples/switch-demo'

module('Example | switch-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('an airplane mode switch, which its label toggles', async function () {
    await render(<template><SwitchDemo /></template>)
    const airplane = new SwitchHarness()
    const label = new LabelHarness()

    await airplane.read('label').should.equal('Airplane Mode')
    // the Label names the switch
    await label.read('control').should.equal(airplane.element)
    await airplane.read('size').should.equal('default')
    await airplane.read('isChecked').should.be.false()
    await airplane.toggle()
    await airplane.read('isChecked').should.be.true()
    await label.click()
    // a click on the label toggles it
    await airplane.read('isChecked').should.be.false()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, LabelHarness, SwitchHarness, the } from '@ember-joinery/test-support'
import FieldSwitch from 'docs-app/examples/field-switch'

module('Example | field-switch', function (hooks) {
  setupRenderingTest(hooks)

  test('a label, then its switch, side by side', async function () {
    await render(<template><FieldSwitch /></template>)
    const field = new FieldHarness()
    const mfa = field.find(SwitchHarness)

    await field.read('orientation').should.equal('horizontal')
    await mfa.read('label').should.equal('Multi-factor authentication')
    // the switch after its label
    await the((await mfa.boxOf()).left > (await field.boxOf('labelElement')).right).should.be.true()
    await mfa.read('isChecked').should.be.false()
    await field.find(LabelHarness).click()
    // a press on the label turns it on
    await mfa.read('isChecked').should.be.true()
    await mfa.toggle()
    await mfa.read('isChecked').should.be.false()
    await a11yAudit()
  })
})

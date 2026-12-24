import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, LabelHarness, SwitchHarness, the } from '@ember-joinery/test-support'
import SwitchDescription from 'docs-app/examples/switch-description'

module('Example | switch-description', function (hooks) {
  setupRenderingTest(hooks)

  test('a label and its description, then the switch', async function () {
    await render(<template><SwitchDescription /></template>)
    const field = new FieldHarness()
    const share = field.find(SwitchHarness)

    await share.read('label').should.equal('Share across devices')
    await field
      .read('description')
      .should.equal('Focus is shared across devices, and turns off when you leave the app.')
    // the switch after its text
    await the((await share.boxOf()).left > (await field.boxOf('content')).right).should.be.true()
    await field.find(LabelHarness).click()
    await share.read('isChecked').should.be.true()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, SwitchHarness } from '@ember-joinery/test-support'
import SwitchInvalid from 'docs-app/examples/switch-invalid'

module('Example | switch-invalid', function (hooks) {
  setupRenderingTest(hooks)

  test('an invalid switch, its field in the destructive colour', async function () {
    await render(<template><SwitchInvalid /></template>)
    const field = new FieldHarness()
    const terms = field.find(SwitchHarness)

    await field.read('isInvalid').should.be.true()
    await terms.read('isInvalid').should.be.true()
    await terms.read('label').should.equal('Accept terms and conditions')
    await field
      .read('description')
      .should.equal('You must accept the terms and conditions to continue.')
    await field
      .styleOf('labelElement', 'color')
      .should.equal(await field.styleOf('element', 'color'))
    await terms.check()
    await terms.read('isChecked').should.be.true()
    await a11yAudit()
  })
})

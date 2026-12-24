import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, FieldHarness } from '@ember-joinery/test-support'
import CheckboxInvalid from 'docs-app/examples/checkbox-invalid'

module('Example | checkbox-invalid', function (hooks) {
  setupRenderingTest(hooks)

  test('an invalid field turns its label and checkbox the destructive colour', async function () {
    await render(<template><CheckboxInvalid /></template>)
    const field = new FieldHarness()
    const terms = field.find(CheckboxHarness)

    await field.read('isInvalid').should.be.true()
    await terms.read('isInvalid').should.be.true()
    await terms.read('label').should.equal('Accept terms and conditions')
    const red = await field.styleOf('element', 'color')
    // its label
    await field.styleOf('labelElement', 'color').should.equal(red)
    // its border
    await terms.styleOf('element', 'border-top-color').should.equal(red)
    await terms.check()
    await terms.read('isChecked').should.be.true()
    await a11yAudit()
  })
})

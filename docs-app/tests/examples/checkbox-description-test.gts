import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, FieldHarness, the } from '@ember-joinery/test-support'
import CheckboxDescription from 'docs-app/examples/checkbox-description'

module('Example | checkbox-description', function (hooks) {
  setupRenderingTest(hooks)

  test('a checked checkbox with a label and a description beside it', async function () {
    await render(<template><CheckboxDescription /></template>)
    const field = new FieldHarness()
    const terms = field.find(CheckboxHarness)

    await terms.read('isChecked').should.be.true()
    await field.read('label').should.equal('Accept terms and conditions')
    await field
      .read('description')
      .should.equal('By clicking this checkbox, you agree to the terms and conditions.')
    await the(flexAlignment(await field.styleOf('element', 'align-items'))).should.equal(
      'flex-start',
    )
    await terms.toggle()
    await terms.read('isChecked').should.be.false()
    await a11yAudit()
  })
})

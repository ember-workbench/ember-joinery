import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, FieldHarness, LabelHarness } from '@ember-joinery/test-support'
import CheckboxBasic from 'docs-app/examples/checkbox-basic'

module('Example | checkbox-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('a checkbox beside its field label', async function () {
    await render(<template><CheckboxBasic /></template>)
    const field = new FieldHarness()
    const terms = field.find(CheckboxHarness)

    await field.read('orientation').should.equal('horizontal')
    await terms.read('label').should.equal('Accept terms and conditions')
    await field.find(LabelHarness).click()
    await terms.read('isChecked').should.be.true()
    await terms.uncheck()
    await terms.read('isChecked').should.be.false()
    await a11yAudit()
  })
})

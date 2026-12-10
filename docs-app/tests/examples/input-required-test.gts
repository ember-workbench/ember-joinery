import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputHarness } from '@ember-joinery/test-support'
import InputRequired from 'docs-app/examples/input-required'
import { RequiredField } from 'docs-app/tests/helpers/harnesses/examples/input-required'

/** The input, and whether its value passes the browser's checks. */
class RequiredInput extends InputHarness {
  get isValid(): boolean {
    return this.control.checkValidity()
  }
}

module('Example | input-required', function (hooks) {
  setupRenderingTest(hooks)

  test('a required input, its label marked with a red star', async function () {
    await render(<template><InputRequired /></template>)
    const field = new RequiredField()
    const input = field.find(RequiredInput)

    await input.read('isRequired').should.be.true()
    await field.read('label').should.equal('Required Field *')
    await field.read('description').should.equal('This field must be filled out.')
    // the star stands out, text-destructive
    await field
      .styleOf('star', 'color')
      .should.not.equal(await field.styleOf('labelElement', 'color'))
    // empty, it is invalid
    await input.read('isValid').should.be.false()
    await input.fillIn('Something')
    await input.read('isValid').should.be.true()
    await a11yAudit()
  })
})

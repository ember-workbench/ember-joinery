import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, InputHarness } from '@ember-joinery/test-support'
import InputInvalid from 'docs-app/examples/input-invalid'

module('Example | input-invalid', function (hooks) {
  setupRenderingTest(hooks)

  test('an invalid input, its field in the destructive colour', async function () {
    await render(<template><InputInvalid /></template>)
    const field = new FieldHarness()
    const input = field.find(InputHarness)

    await field.read('isInvalid').should.be.true()
    await input.read('isInvalid').should.be.true()
    await input.read('label').should.equal('Invalid Input')
    await field.read('description').should.equal('This field contains validation errors.')
    // aria-invalid:border-destructive, as the field
    await input
      .styleOf('element', 'border-top-color')
      .should.equal(await field.styleOf('element', 'color'))
    await a11yAudit()
  })
})

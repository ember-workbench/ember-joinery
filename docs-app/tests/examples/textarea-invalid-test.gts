import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, TextareaHarness } from '@ember-joinery/test-support'
import TextareaInvalid from 'docs-app/examples/textarea-invalid'

module('Example | textarea-invalid', function (hooks) {
  setupRenderingTest(hooks)

  test('an invalid textarea, its field in the destructive colour', async function () {
    await render(<template><TextareaInvalid /></template>)
    const field = new FieldHarness()
    const message = field.find(TextareaHarness)

    await field.read('isInvalid').should.be.true()
    await message.read('isInvalid').should.be.true()
    await field.read('description').should.equal('Please enter a valid message.')
    // its label in the field colour
    await field
      .styleOf('labelElement', 'color')
      .should.equal(await field.styleOf('element', 'color'))
    await a11yAudit()
  })
})

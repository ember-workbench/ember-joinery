import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, TextareaHarness } from '@ember-joinery/test-support'
import TextareaField from 'docs-app/examples/textarea-field'

module('Example | textarea-field', function (hooks) {
  setupRenderingTest(hooks)

  test('a labelled textarea with its description above it', async function () {
    await render(<template><TextareaField /></template>)
    const field = new FieldHarness()
    const message = field.find(TextareaHarness)

    await message.read('label').should.equal('Message')
    await field.read('description').should.equal('Enter your message below.')
    await message.read('placeholder').should.equal('Type your message here.')
    await message.fillIn('Hello')
    await message.read('value').should.equal('Hello')
    await a11yAudit()
  })
})

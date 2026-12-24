import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, TextareaHarness, the } from '@ember-joinery/test-support'
import FieldTextarea from 'docs-app/examples/field-textarea'

module('Example | field-textarea', function (hooks) {
  setupRenderingTest(hooks)

  test('a feedback textarea, four rows tall, with its help text', async function () {
    await render(<template><FieldTextarea /></template>)
    const field = new FieldHarness()
    const feedback = field.find(TextareaHarness)

    await field.read('label').should.equal('Feedback')
    await field.read('description').should.equal('Share your thoughts about our service.')
    await feedback.read('label').should.equal('Feedback')
    await feedback.read('placeholder').should.equal('Your feedback helps us improve...')
    await the(feedback.control.rows).should.equal(4)
    await feedback.fillIn('Great service!')
    await feedback.read('value').should.equal('Great service!')
    await a11yAudit()
  })
})

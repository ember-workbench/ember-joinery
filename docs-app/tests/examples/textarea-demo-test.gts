import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TextareaHarness } from '@ember-joinery/test-support'
import TextareaDemo from 'docs-app/examples/textarea-demo'

module('Example | textarea-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a textarea that takes several lines', async function () {
    await render(<template><TextareaDemo /></template>)
    const textarea = new TextareaHarness()

    await textarea.read('placeholder').should.equal('Type your message here.')
    await textarea.read('label').should.equal('Type your message here.')
    await textarea.fillIn('Line one\nLine two')
    await textarea.read('value').should.equal('Line one\nLine two')
    await a11yAudit()
  })
})

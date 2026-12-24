import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, TextareaHarness, the } from '@ember-joinery/test-support'
import TextareaButton from 'docs-app/examples/textarea-button'

module('Example | textarea-button', function (hooks) {
  setupRenderingTest(hooks)

  test('a textarea with a send button below it, as wide as it', async function () {
    await render(<template><TextareaButton /></template>)
    const textarea = new TextareaHarness()
    const send = new ButtonHarness()

    await textarea.fillIn('Hi there')
    await textarea.read('value').should.equal('Hi there')
    await send.read('label').should.equal('Send message')
    await send.read('variant').should.equal('default')
    const box = await textarea.boxOf()
    const button = await send.boxOf()
    // the button is below
    await the(button.top >= box.bottom).should.be.true()
    // grid: the same width
    await the(Math.round(button.width)).should.equal(Math.round(box.width))
    await a11yAudit()
  })
})

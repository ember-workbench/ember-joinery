import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputHarness } from '@ember-joinery/test-support'
import InputBasic from 'docs-app/examples/input-basic'

module('Example | input-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('a text input, named by its placeholder, that takes what you type', async function () {
    await render(<template><InputBasic /></template>)
    const input = new InputHarness()

    await input.read('type').should.equal('text')
    await input.read('placeholder').should.equal('Enter text')
    // with nothing else, the placeholder names it
    await input.read('label').should.equal('Enter text')
    await input.fillIn('Hello')
    await input.read('value').should.equal('Hello')
    await a11yAudit()
  })
})

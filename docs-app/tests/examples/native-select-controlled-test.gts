import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, NativeSelectHarness } from '@ember-joinery/test-support'
import NativeSelectControlled from 'docs-app/examples/native-select-controlled'

module('Example | native-select-controlled', function (hooks) {
  setupRenderingTest(hooks)

  test('the parent owns the status: the select and the button both change it', async function () {
    await render(<template><NativeSelectControlled /></template>)
    const status = new NativeSelectHarness('status')
    const markDone = new ButtonHarness('mark-done')

    // it shows @value
    await status.read('value').should.equal('in-progress')
    await status.select('todo')
    // @onValueChange took the choice
    await status.read('selectedText').should.equal('Todo')

    await markDone.click()
    // and the parent can set it
    await status.read('value').should.equal('done')
    await markDone.read('isDisabled').should.be.true()
    await a11yAudit()
  })
})

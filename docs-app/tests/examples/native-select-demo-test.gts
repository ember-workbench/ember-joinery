import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NativeSelectHarness } from '@ember-joinery/test-support'
import NativeSelectDemo from 'docs-app/examples/native-select-demo'

module('Example | native-select-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a status select that starts on its prompt', async function () {
    await render(<template><NativeSelectDemo /></template>)
    const status = new NativeSelectHarness()

    await status.read('label').should.equal('Status')
    await status.read('options').should.eql(['', 'todo', 'in-progress', 'done', 'cancelled'])
    await status.read('selectedText').should.equal('Select status')
    await status.select('in-progress')
    await status.read('value').should.equal('in-progress')
    await status.read('selectedText').should.equal('In Progress')
    await a11yAudit()
  })
})

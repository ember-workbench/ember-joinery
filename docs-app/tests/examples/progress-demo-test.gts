import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ProgressHarness } from '@ember-joinery/test-support'
import ProgressDemo from 'docs-app/examples/progress-demo'

module('Example | progress-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('it starts at 13%, and moves to 66% half a second later', async function () {
    await render(<template><ProgressDemo /></template>)
    const progress = new ProgressHarness()

    await progress.read('value').should.equal(13)
    await progress.read('label').should.equal('Progress')
    await waitUntil(() => progress.value === 66, { timeout: 2000 })
    await progress.read('valueText').should.equal('66%')
    await progress.attributeOf('indicator', 'style').should.equal('transform: translateX(-34%)')
    await a11yAudit()
  })
})

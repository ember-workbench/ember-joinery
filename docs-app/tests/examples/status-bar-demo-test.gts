import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, StatusBarHarness } from '@ember-joinery/test-support'
import StatusBarDemo from 'docs-app/examples/status-bar-demo'

module('Example | status-bar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('Save puts a message in the live item', async function () {
    await render(<template><StatusBarDemo /></template>)
    const bar = new StatusBarHarness()

    await bar.read('items').should.eql(['main', '', 'Line 12, Column 4', 'UTF-8'])
    await bar.read('liveText').should.equal('')

    await new ButtonHarness().click()
    // assistive technology announces it
    await bar.read('liveText').should.equal('Saved')
    await a11yAudit()
  })
})

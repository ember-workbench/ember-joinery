import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleHarness } from '@ember-joinery/test-support'
import ToggleHeadless from 'docs-app/examples/toggle-headless'

module('Example | toggle-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a toggle that shows its state', async function () {
    await render(<template><ToggleHeadless /></template>)
    const toggle = new ToggleHarness()
    await toggle.read('text').should.equal('Notifications off')
    await toggle.read('isPressed').should.be.false()
    await toggle.toggle()
    await toggle.read('isPressed').should.be.true()
    await toggle.read('state').should.equal('on')
    await a11yAudit()
  })
})

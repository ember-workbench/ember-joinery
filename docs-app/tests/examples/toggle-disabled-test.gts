import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleHarness, the } from '@ember-joinery/test-support'
import ToggleDisabled from 'docs-app/examples/toggle-disabled'

module('Example | toggle-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('two disabled toggles, which a press leaves off', async function () {
    await render(<template><ToggleDisabled /></template>)
    const toggles = ToggleHarness.findAll()
    await the(toggles).should.have.length(2)
    for (const toggle of toggles) {
      await toggle.read('isDisabled').should.be.true()
      await toggle.toggle().catch(() => undefined)
      await toggle.read('isPressed').should.be.false()
    }
    await toggles[1]!.read('variant').should.equal('outline')
    await a11yAudit()
  })
})

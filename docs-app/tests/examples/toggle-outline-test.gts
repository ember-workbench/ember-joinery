import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleHarness } from '@ember-joinery/test-support'
import ToggleOutline from 'docs-app/examples/toggle-outline'

module('Example | toggle-outline', function (hooks) {
  setupRenderingTest(hooks)

  test('two outline toggles with an icon and a label', async function () {
    await render(<template><ToggleOutline /></template>)
    const [italic, bold] = ToggleHarness.findAll()
    await italic!.read('label').should.equal('Toggle italic')
    await italic!.read('text').should.equal('Italic')
    await bold!.read('variant').should.equal('outline')
    await bold!.toggle()
    await bold!.read('isPressed').should.be.true()
    await italic!.read('isPressed').should.be.false()
    await a11yAudit()
  })
})

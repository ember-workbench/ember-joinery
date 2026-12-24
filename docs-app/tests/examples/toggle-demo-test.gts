import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleHarness, IconHarness } from '@ember-joinery/test-support'
import ToggleDemo from 'docs-app/examples/toggle-demo'

module('Example | toggle-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a small outline toggle whose bookmark fills when it is on', async function () {
    await render(<template><ToggleDemo /></template>)
    const toggle = new ToggleHarness()
    await toggle.read('label').should.equal('Toggle bookmark')
    await toggle.read('variant').should.equal('outline')
    await toggle.read('size').should.equal('sm')
    const icon = toggle.find(IconHarness)
    const empty = await icon.styleOf('element', 'fill')
    await toggle.toggle()
    await toggle.read('isPressed').should.be.true()
    // group-data-[state=on]/toggle:fill-foreground
    await icon.styleOf('element', 'fill').should.not.equal(empty)
    await a11yAudit()
  })
})

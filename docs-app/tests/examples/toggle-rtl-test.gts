import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleHarness, IconHarness, the } from '@ember-joinery/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import ToggleRtl from 'docs-app/examples/toggle-rtl'

module('Example | toggle-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the icon leads on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><ToggleRtl /></DirectionProvider>
      </template>,
    )
    const toggle = new ToggleHarness()
    await toggle.read('text').should.equal('إشارة مرجعية')
    const icon = await toggle.find(IconHarness).boxOf()
    const box = await toggle.boxOf()
    // the icon is on the right
    await the(icon.left > box.left + box.width / 2).should.be.true()
    await toggle.toggle()
    await toggle.read('isPressed').should.be.true()
    await a11yAudit()
  })
})

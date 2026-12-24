import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleHarness, the } from '@ember-joinery/test-support'
import ToggleSizes from 'docs-app/examples/toggle-sizes'

module('Example | toggle-sizes', function (hooks) {
  setupRenderingTest(hooks)

  test('small, default and large', async function () {
    await render(<template><ToggleSizes /></template>)
    const toggles = ToggleHarness.findAll()
    await the(toggles.map(toggle => toggle.size)).should.eql(['sm', 'default', 'lg'])
    const heights = await Promise.all(toggles.map(toggle => toggle.styleOf('element', 'height')))
    await the(heights).should.eql(['28px', '32px', '36px'])
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PanZoomHarness } from '@ember-joinery/test-support'
import PanZoomControlled from 'docs-app/examples/pan-zoom-controlled'

module('Example | pan-zoom-controlled', function (hooks) {
  setupRenderingTest(hooks)

  test('the app owns the state, with its own limits and step', async function (assert) {
    await render(<template><PanZoomControlled /></template>)
    const grid = new PanZoomHarness('grid')
    assert.dom('[data-test-state]').hasText('x -80, y -40, zoom 1.5')
    await grid.clickButton('pan-right')
    assert.dom('[data-test-state]').hasText('x -160, y -40, zoom 1.5')
    await grid.press('0')
    assert.dom('[data-test-state]').hasText('x 0, y 0, zoom 1')
    for (let i = 0; i < 4; i++) await grid.clickButton('zoom-out')
    assert.strictEqual(grid.zoom, 0.5, 'it stops at @minZoom')
    await a11yAudit()
  })
})

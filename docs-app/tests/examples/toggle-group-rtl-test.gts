import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleGroupHarness, the } from '@ember-joinery/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import ToggleGroupRtl from 'docs-app/examples/toggle-group-rtl'

module('Example | toggle-group-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the items run from the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><ToggleGroupRtl /></DirectionProvider>
      </template>,
    )
    const group = new ToggleGroupHarness()
    await group.read('value').should.eql(['list'])
    const list = await group.boxOf(group.items[0]!)
    const grid = await group.boxOf(group.items[1]!)
    // the first item is on the right
    await the(list.left > grid.left).should.be.true()
    await group.focus('list')
    await group.press('ArrowLeft')
    // the left arrow moves forward
    await group.read('focused').should.equal('grid')
    await group.toggle('cards')
    await group.read('value').should.eql(['cards'])
    await a11yAudit()
  })
})

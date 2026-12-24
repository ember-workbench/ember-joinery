import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SplitViewHarness, pressKey, the } from '@ember-joinery/test-support'
import SplitViewModes from 'docs-app/examples/split-view-modes'

module('Example | split-view-modes', function (hooks) {
  setupRenderingTest(hooks)

  test('overlay: the sidebar comes over the detail, and Escape closes it', async function () {
    await render(
      <template>
        <div style="width: 900px"><SplitViewModes /></div>
      </template>,
    )
    const view = new SplitViewHarness('overlay')

    await view.read('sidebarLayout').should.equal('hidden')
    await view.toggleSidebar()
    await view.read('sidebarLayout').should.equal('overlaid')
    await the(Boolean(view.backdrop)).should.be.true()
    await view.isFocusedAt('sidebar').should.be.true()
    await a11yAudit()
    await pressKey('Escape')
    await view.read('sidebarLayout').should.equal('hidden')
    await view.isFocusedAt('sidebarToggle').should.be.true()
  })

  test('displace: the sidebar pushes the detail off the edge', async function () {
    await render(
      <template>
        <div style="width: 900px"><SplitViewModes /></div>
      </template>,
    )
    const view = new SplitViewHarness('displace')

    await view.toggleSidebar()
    await view.read('sidebarLayout').should.equal('displaced')
    const detail = await view.boxOf('detail')
    const frame = await view.boxOf()
    await the(detail.right > frame.right + 50).should.be.true()
    await a11yAudit()
  })
})

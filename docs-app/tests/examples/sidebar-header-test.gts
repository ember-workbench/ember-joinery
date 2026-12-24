import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, the } from '@ember-joinery/test-support'
import SidebarHeader from 'docs-app/examples/sidebar-header'
import { WorkspaceSidebar } from 'docs-app/tests/helpers/harnesses/examples/sidebar-header'

module('Example | sidebar-header', function (hooks) {
  setupRenderingTest(hooks)

  test("the header's menu button opens a workspace menu as wide as itself", async function () {
    await render(<template><SidebarHeader /></template>)
    const sidebar = new WorkspaceSidebar()
    const workspace = sidebar.find(DropdownMenuHarness)
    const button = sidebar.menuButton('Select Workspace')
    // the menu button is its trigger
    await workspace.read('trigger').should.equal(button.element)
    await sidebar.read('isInHeader', button.element).should.be.true()

    await workspace.open()
    await button.read('isExpanded').should.be.true()
    await workspace.read('items').should.eql(['Acme Inc', 'Acme Corp.'])
    // The test container is drawn at half size, and the menu, in the top layer, isn't: its
    // width is the button's box, which anchoring sets as --jn-anchor-width.
    const anchorWidth = Number.parseFloat(await workspace.styleOf('content', '--jn-anchor-width'))
    // anchoring measures the button's box
    await the(Math.abs(anchorWidth - (await button.boxOf()).width) < 1).should.be.true()
    // w-(--radix-popper-anchor-width): as wide as the button, and min-w-32
    const width = Number.parseFloat(await workspace.styleOf('content', 'width'))
    await the(width).should.equal(Math.max(anchorWidth, 128))
    await a11yAudit()

    await workspace.close()
    await sidebar.toggle()
    // the trigger in the page closes the sidebar
    await sidebar.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

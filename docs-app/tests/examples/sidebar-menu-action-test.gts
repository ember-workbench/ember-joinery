import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, SidebarHarness, the } from '@ember-joinery/test-support'
import SidebarMenuAction from 'docs-app/examples/sidebar-menu-action'

module('Example | sidebar-menu-action', function (hooks) {
  setupRenderingTest(hooks)

  test("each project's action opens its menu to the right, and its item stays highlighted", async function () {
    await render(<template><SidebarMenuAction /></template>)
    const sidebar = new SidebarHarness()
    const menus = sidebar.findAll(DropdownMenuHarness)
    // one menu for each project
    await the(menus).should.have.length(5)
    const travel = menus[2]!
    await travel.classesOf('trigger').should.include('jn-sidebar-menu-action')
    await travel.textOf('trigger').should.equal('More')
    const button = sidebar.menuButton('Travel')
    const before = await button.styleOf('element', 'background-color')

    await travel.openWithKeyboard()
    await travel.read('isOpen').should.be.true()
    await travel.read('side').should.equal('right')
    await travel.read('align').should.equal('start')
    await travel.read('items').should.eql(['Edit Project', 'Delete Project'])
    // the item has an open menu: group-has-[[data-state=open]]/menu-item:bg-sidebar-accent
    await button.styleOf('element', 'background-color').should.not.equal(before)
    await a11yAudit()

    await travel.pressEscape()
    await travel.read('isOpen').should.be.false()
    // focus goes back to the action
    await travel.isFocusedAt('trigger').should.be.true()
  })
})

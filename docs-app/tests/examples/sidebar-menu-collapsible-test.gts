import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SidebarHarness } from '@ember-joinery/test-support'
import SidebarMenuCollapsible from 'docs-app/examples/sidebar-menu-collapsible'

/** The sidebar, with the list item around a menu button. */
class CollapsibleSidebar extends SidebarHarness {
  listItemOf(button: Element): HTMLLIElement | null {
    return button.closest('li')
  }
}

module('Example | sidebar-menu-collapsible', function (hooks) {
  setupRenderingTest(hooks)

  test('each section opens and closes its submenu; the first starts open', async function () {
    await render(<template><SidebarMenuCollapsible /></template>)
    const sidebar = new CollapsibleSidebar()
    const [started, build] = sidebar.menuButtons
    await started!.read('label').should.equal('Getting Started')
    await started!.read('isExpanded').should.be.true()
    await build!.read('isExpanded').should.be.false()
    await sidebar.read('menuSubButtonLabels').should.eql(['Installation', 'Project Structure'])
    // each collapsible is a menu item
    await sidebar.read('elements', 'menu-item').should.have.length(4)
    await sidebar
      .classesOf(sidebar.listItemOf(started!.element))
      .should.include('group/collapsible')

    await build!.click()
    await build!.read('isExpanded').should.be.true()
    await sidebar.read('menuSubButtons').should.have.length(14)
    await started!.click()
    await started!.read('isExpanded').should.be.false()
    await sidebar.read('menuSubButtons').should.have.length(12)
    await a11yAudit()
  })
})

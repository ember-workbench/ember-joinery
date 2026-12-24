import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, SidebarHarness } from '@ember-joinery/test-support'
import SidebarControlled from 'docs-app/examples/sidebar-controlled'

module('Example | sidebar-controlled', function (hooks) {
  setupRenderingTest(hooks)

  test('a button of its own opens and closes the sidebar, through @open', async function () {
    await render(<template><SidebarControlled /></template>)
    const sidebar = new SidebarHarness()
    const button = new ButtonHarness({ within: sidebar.inset! })
    await sidebar.read('isOpen').should.be.true()
    await button.read('label').should.equal('Close Sidebar')

    await button.click()
    await sidebar.read('isOpen').should.be.false()
    await button.read('label').should.equal('Open Sidebar')
    await a11yAudit()

    await sidebar.pressShortcut()
    // the shortcut tells @onOpenChange, which opens it
    await sidebar.read('isOpen').should.be.true()
    await button.read('label').should.equal('Close Sidebar')
    await a11yAudit()
  })
})

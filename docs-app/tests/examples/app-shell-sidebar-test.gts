import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShellHarness, SidebarHarness, the } from '@ember-joinery/test-support'
import AppShellSidebar from 'docs-app/examples/app-shell-sidebar'

module('Example | app-shell-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test("Joinery's Sidebar starts under the shell's header, and its trigger collapses it", async function () {
    await render(<template><AppShellSidebar /></template>)
    const shell = new AppShellHarness()
    const sidebar = new SidebarHarness()
    await sidebar.read('menuButtonLabels').should.eql(['Home', 'Inbox', 'Settings'])
    // the trigger is in the header
    await the(shell.header.contains(sidebar.trigger)).should.be.true()
    // the sidebar starts below the header
    await sidebar.styleOf('container', 'top').should.equal(await shell.styleOf('header', 'height'))
    await sidebar.read('state').should.equal('expanded')
    await sidebar.toggle()
    await sidebar.read('state').should.equal('collapsed')
    // down to its icons
    await sidebar.read('collapsible').should.equal('icon')
    await a11yAudit()
  })
})

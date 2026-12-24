import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, the } from '@ember-joinery/test-support'
import SidebarFooter from 'docs-app/examples/sidebar-footer'
import { AccountSidebar } from 'docs-app/tests/helpers/harnesses/examples/sidebar-footer'

module('Example | sidebar-footer', function (hooks) {
  setupRenderingTest(hooks)

  test("the footer's menu button opens the account menu above it", async function () {
    await render(<template><SidebarFooter /></template>)
    const sidebar = new AccountSidebar()
    const account = sidebar.find(DropdownMenuHarness)
    await sidebar.locate('footer').should.not.be.absent()
    const footer = await sidebar.boxOf('footer')
    const inner = await sidebar.boxOf('inner')
    // the footer sits at the bottom of the sidebar
    await the(Math.round(footer.bottom)).should.equal(Math.round(inner.bottom))

    await account.open()
    await account.read('side').should.equal('top')
    await account.read('items').should.eql(['Account', 'Billing', 'Sign out'])
    await a11yAudit()
  })
})

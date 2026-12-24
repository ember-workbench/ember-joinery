import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SidebarHarness } from '@ember-joinery/test-support'
import SidebarMenu from 'docs-app/examples/sidebar-menu'

module('Example | sidebar-menu', function (hooks) {
  setupRenderingTest(hooks)

  test("the projects' links, each a menu button", async function () {
    await render(<template><SidebarMenu /></template>)
    const sidebar = new SidebarHarness()
    await sidebar.read('groupLabels').should.eql(['Projects'])
    await sidebar
      .read('menuButtonLabels')
      .should.eql(['Design Engineering', 'Sales & Marketing', 'Travel', 'Support', 'Feedback'])
    for (const button of sidebar.menuButtons) {
      await button.tagNameOf().should.equal('a')
      await button.read('href').should.equal('#')
      await button.read('isActive').should.be.false()
    }
    await a11yAudit()
  })
})

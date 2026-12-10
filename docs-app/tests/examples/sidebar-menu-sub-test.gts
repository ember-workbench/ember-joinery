import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import SidebarMenuSub from 'docs-app/examples/sidebar-menu-sub'
import { DocsSidebar } from 'docs-app/tests/helpers/harnesses/examples/sidebar-menu-sub'

module('Example | sidebar-menu-sub', function (hooks) {
  setupRenderingTest(hooks)

  test("each section's links, in a submenu under it", async function () {
    await render(<template><SidebarMenuSub /></template>)
    const sidebar = new DocsSidebar()
    await sidebar
      .read('menuButtonLabels')
      .should.eql(['Getting Started', 'Build Your Application', 'API Reference', 'Architecture'])
    await sidebar.read('menuSubButtons').should.have.length(25)
    const fetching = sidebar.menuSubButton('Data Fetching')
    await fetching.tagNameOf().should.equal('a')
    await fetching.read('size').should.equal('md')
    // upstream's data marks it, and never passes it on
    await fetching.read('isActive').should.be.false()
    // a line at its start
    await sidebar
      .styleOf(sidebar.submenuOf('Data Fetching'), 'border-left-width')
      .should.equal('1px')
    // h-7
    await fetching.styleOf('element', 'height').should.equal('28px')
    await a11yAudit()
  })
})

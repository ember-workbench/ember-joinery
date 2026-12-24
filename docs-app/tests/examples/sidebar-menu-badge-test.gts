import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SidebarHarness } from '@ember-joinery/test-support'
import SidebarMenuBadge from 'docs-app/examples/sidebar-menu-badge'

module('Example | sidebar-menu-badge', function (hooks) {
  setupRenderingTest(hooks)

  test('each project shows its count at its end', async function () {
    await render(<template><SidebarMenuBadge /></template>)
    const sidebar = new SidebarHarness()
    await sidebar.read('menuButtons').should.have.length(5)
    await sidebar.read('badges').should.eql(['24', '12', '3', '21', '8'])
    const [badge] = sidebar.elements('menu-badge')
    await sidebar.styleOf(badge!, 'position').should.equal('absolute')
    // a click goes through to the button
    await sidebar.styleOf(badge!, 'pointer-events').should.equal('none')
    await sidebar.styleOf(badge!, 'font-variant-numeric').should.equal('tabular-nums')
    await a11yAudit()
  })
})

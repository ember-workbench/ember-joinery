import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SidebarHarness } from '@ember-joinery/test-support'
import SidebarRsc from 'docs-app/examples/sidebar-rsc'

module('Example | sidebar-rsc', function (hooks) {
  setupRenderingTest(hooks)

  test('skeletons stand in for the projects while they load', async function () {
    // Not awaited: render() would wait the three seconds the projects take to load.
    void render(<template><SidebarRsc /></template>)
    await waitUntil(
      () =>
        new SidebarHarness().exists && new SidebarHarness().elements('menu-skeleton').length > 0,
    )
    const sidebar = new SidebarHarness()
    await sidebar.read('elements', 'menu-skeleton').should.have.length(5)
    await sidebar.read('menuButtons').should.have.length(0)

    await settled()
    await sidebar.read('elements', 'menu-skeleton').should.have.length(0)
    await sidebar
      .read('menuButtonLabels')
      .should.eql(['Design Engineering', 'Sales & Marketing', 'Travel', 'Support', 'Feedback'])
    await a11yAudit()
  })
})

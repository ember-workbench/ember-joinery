import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { IconHarness, SidebarHarness } from '@ember-joinery/test-support'
import SidebarGroup from 'docs-app/examples/sidebar-group'

module('Example | sidebar-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a group: its label, and a menu of buttons with icons', async function () {
    await render(<template><SidebarGroup /></template>)
    const sidebar = new SidebarHarness()
    await sidebar.read('groupLabels').should.eql(['Help'])
    await sidebar.read('menuButtonLabels').should.eql(['Support', 'Feedback'])
    const support = sidebar.menuButton('Support')
    await support.tagNameOf().should.equal('button')
    await new IconHarness({ within: support.element }).read('isDecorative').should.be.true()
    await support.styleOf('element', 'height').should.equal('32px')
    await support.focus()
    // a menu button takes focus
    await support.read('isFocused').should.be.true()
    await a11yAudit()
  })
})

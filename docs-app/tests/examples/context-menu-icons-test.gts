import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ContextMenuHarness, IconHarness } from '@ember-joinery/test-support'
import ContextMenuIcons from 'docs-app/examples/context-menu-icons'

module('Example | context-menu-icons', function (hooks) {
  setupRenderingTest(hooks)

  test('Copy, Cut and Paste with their icons, and Delete', async function () {
    await render(<template><ContextMenuIcons /></template>)
    const menu = new ContextMenuHarness()
    await menu.open()
    await menu.read('items').should.eql(['Copy', 'Cut', 'Paste', 'Delete'])
    for (const label of menu.items) {
      // `${label}'s icon`
      await new IconHarness({ within: menu.item(label) }).read('isDecorative').should.be.true()
    }
    await menu.read('variant', 'Delete').should.equal('destructive')
    await a11yAudit()
  })
})

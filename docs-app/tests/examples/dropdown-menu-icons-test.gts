import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, IconHarness } from '@ember-joinery/test-support'
import DropdownMenuIcons from 'docs-app/examples/dropdown-menu-icons'

module('Example | dropdown-menu-icons', function (hooks) {
  setupRenderingTest(hooks)

  test('an icon before each item’s text, and a destructive Log out', async function () {
    await render(<template><DropdownMenuIcons /></template>)
    const menu = new DropdownMenuHarness()
    await menu.open()
    await menu.read('items').should.eql(['Profile', 'Billing', 'Settings', 'Log out'])
    for (const label of menu.items) {
      const icon = new IconHarness({ within: menu.item(label) })
      // `${label}'s icon is decorative`
      await icon.read('isDecorative').should.be.true()
      // size-4
      await icon.styleOf('element', 'width').should.equal('16px')
    }
    await menu.read('variant', 'Log out').should.equal('destructive')
    await a11yAudit()
  })
})

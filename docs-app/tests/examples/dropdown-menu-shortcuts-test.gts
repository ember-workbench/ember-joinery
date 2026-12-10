import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import DropdownMenuShortcuts from 'docs-app/examples/dropdown-menu-shortcuts'
import { ShortcutMenu } from 'docs-app/tests/helpers/harnesses/examples/dropdown-menu-shortcuts'

module('Example | dropdown-menu-shortcuts', function (hooks) {
  setupRenderingTest(hooks)

  test('each item shows its shortcut at its end', async function () {
    await render(<template><DropdownMenuShortcuts /></template>)
    const menu = new ShortcutMenu()
    await menu.open()
    await menu.read('items').should.eql(['Profile', 'Billing', 'Settings', 'Log out'])
    await the(menu.items.map(item => menu.shortcut(item))).should.eql(['⇧⌘P', '⌘B', '⌘S', '⇧⌘Q'])
    const item = await menu.boxOf(menu.item('Billing'))
    const shortcut = await menu.boxOf(menu.shortcutOf('Billing'))
    // at the end of its item
    await the(Math.abs(shortcut.right - (item.right - 6)) <= 1).should.be.true()
    await a11yAudit()
  })
})

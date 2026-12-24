import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, DropdownMenuHarness, pressKey, the } from '@ember-joinery/test-support'
import DropdownMenuDemo from 'docs-app/examples/dropdown-menu-demo'

module('Example | dropdown-menu-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a menu with shortcuts, groups and a submenu, opened by the outline button', async function () {
    await render(<template><DropdownMenuDemo /></template>)
    const menu = new DropdownMenuHarness()
    const button = new ButtonHarness()
    await button.read('label').should.equal('Open')
    await button.read('variant').should.equal('outline')
    // the button is the trigger
    await menu.read('trigger').should.equal(button.element)

    await menu.open()
    await menu.read('isShown').should.be.true()
    // w-40
    await menu.styleOf('content', 'width').should.equal('160px')
    await menu.read('align').should.equal('start')
    await menu.read('labels').should.eql(['My Account'])
    await menu
      .read('items')
      .should.eql([
        'Profile',
        'Billing',
        'Settings',
        'Team',
        'Invite users',
        'New Team',
        'GitHub',
        'Support',
        'API',
        'Log out',
      ])
    await menu.read('shortcut', 'Profile').should.equal('⇧⌘P')
    await menu.read('shortcut', 'New Team').should.equal('⌘+T')
    await menu.read('shortcut', 'Log out').should.equal('⇧⌘Q')
    await menu.read('separators').should.equal(3)
    await menu.read('isDisabled', 'API').should.be.true()
    await a11yAudit()

    const invite = menu.sub('Invite users')
    await invite.open()
    await the(invite.items).should.eql(['Email', 'Message', 'More...'])
    await the(invite.separators).should.equal(1)
    await a11yAudit()

    await menu.pressEscape()
    await menu.read('isOpen').should.be.false()
    // focus is back on the button
    await button.read('isFocused').should.be.true()

    await menu.openWithKeyboard()
    await menu.read('highlighted').should.equal('Profile')
    await pressKey('End')
    await menu.read('highlighted').should.equal('Log out')
    await pressKey('Enter')
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

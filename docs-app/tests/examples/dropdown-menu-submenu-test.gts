import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, pressKey, the } from '@ember-joinery/test-support'
import DropdownMenuSubmenu from 'docs-app/examples/dropdown-menu-submenu'

module('Example | dropdown-menu-submenu', function (hooks) {
  setupRenderingTest(hooks)

  test('a submenu with a submenu of its own, by pointer and keyboard', async function () {
    await render(<template><DropdownMenuSubmenu /></template>)
    const menu = new DropdownMenuHarness()
    await menu.open()
    await menu.read('items').should.eql(['Team', 'Invite users', 'New Team'])

    const invite = menu.sub('Invite users')
    await invite.open()
    await the(invite.items).should.eql(['Email', 'Message', 'More options', 'Advanced...'])
    await the(invite.side).should.equal('right')
    const more = invite.sub('More options')
    await more.open()
    await the(more.items).should.eql(['Calendly', 'Slack', 'Webhook'])
    await a11yAudit()

    await more.select('Slack')
    // selecting deep inside closes the whole menu
    await menu.read('isOpen').should.be.false()

    await menu.openWithKeyboard()
    await pressKey('ArrowDown')
    await pressKey('ArrowRight')
    await the(invite.highlighted).should.equal('Email')
    await pressKey('ArrowLeft')
    await the(invite.isOpen).should.be.false()
    await menu.read('highlighted').should.equal('Invite users')
    await a11yAudit()
  })
})

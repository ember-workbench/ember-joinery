import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, the } from '@ember-joinery/test-support'
import DropdownMenuComplex from 'docs-app/examples/dropdown-menu-complex'

module('Example | dropdown-menu-complex', function (hooks) {
  setupRenderingTest(hooks)

  test('groups, icons, checkbox items and three levels of submenus', async function () {
    await render(<template><DropdownMenuComplex /></template>)
    const menu = new DropdownMenuHarness()
    await menu.open()
    await menu.read('labels').should.eql(['File', 'View', 'Account'])
    await menu
      .read('items')
      .should.eql([
        'New File',
        'New Folder',
        'Open Recent',
        'Save',
        'Export',
        'Show Sidebar',
        'Show Status Bar',
        'Theme',
        'Profile',
        'Billing',
        'Settings',
        'Help & Support',
        'Documentation',
        'Sign Out',
      ])
    await menu.read('isChecked', 'Show Sidebar').should.be.true()
    await menu.read('isChecked', 'Show Status Bar').should.be.false()
    await menu.read('variant', 'Sign Out').should.equal('destructive')
    await a11yAudit()

    const recent = menu.sub('Open Recent')
    await recent.open()
    await the(recent.labels).should.eql(['Recent Projects'])
    await the(recent.items).should.eql([
      'Project Alpha',
      'Project Beta',
      'More Projects',
      'Browse...',
    ])
    const more = recent.sub('More Projects')
    await more.open()
    await the(more.items).should.eql(['Project Gamma', 'Project Delta'])

    const theme = menu.sub('Theme')
    await theme.open()
    // another submenu closes the first
    await the(recent.isOpen).should.be.false()
    await the(theme.items).should.eql(['Light', 'Dark', 'System'])
    await the(theme.isChecked('Light')).should.be.true()
    await theme.select('Dark')
    await menu.open()
    await menu.sub('Theme').open()
    await the(menu.sub('Theme').isChecked('Dark')).should.be.true()

    const settings = menu.sub('Settings')
    await settings.open()
    const notifications = settings.sub('Notifications')
    await notifications.open()
    await the(notifications.labels).should.eql(['Notification Types'])
    await the(notifications.isChecked('Push Notifications')).should.be.true()
    // it shares Show Sidebar’s state
    await the(notifications.isChecked('Email Notifications')).should.be.true()
    await a11yAudit()
  })
})

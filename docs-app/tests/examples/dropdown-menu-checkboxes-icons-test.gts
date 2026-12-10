import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { pressKey, the } from '@ember-joinery/test-support'
import DropdownMenuCheckboxesIcons from 'docs-app/examples/dropdown-menu-checkboxes-icons'
import { PreferencesMenu } from 'docs-app/tests/helpers/harnesses/examples/dropdown-menu-checkboxes-icons'

module('Example | dropdown-menu-checkboxes-icons', function (hooks) {
  setupRenderingTest(hooks)

  test('notification preferences, each with an icon and a check while on', async function () {
    await render(<template><DropdownMenuCheckboxesIcons /></template>)
    const menu = new PreferencesMenu()
    await menu.openWithKeyboard()
    await menu.read('label').should.equal('Notifications')
    await menu.read('labels').should.eql(['Notification Preferences'])
    await menu
      .read('items')
      .should.eql(['Email notifications', 'SMS notifications', 'Push notifications'])
    await the(menu.items.map(item => menu.isChecked(item))).should.eql([true, false, true])
    // its icon, no check
    await menu.read('icons', 'SMS notifications').should.have.length(1)
    // its icon and a check
    await menu.read('icons', 'Email notifications').should.have.length(2)
    await a11yAudit()

    await pressKey('ArrowDown')
    await pressKey('Enter')
    await menu.open()
    // Enter toggled it
    await menu.read('isChecked', 'SMS notifications').should.be.true()
    await a11yAudit()
  })
})

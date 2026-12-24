import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ContextMenuHarness, the } from '@ember-joinery/test-support'
import ContextMenuCheckboxes from 'docs-app/examples/context-menu-checkboxes'

module('Example | context-menu-checkboxes', function (hooks) {
  setupRenderingTest(hooks)

  test('three settings, unchecked, which stay so as upstream’s do', async function () {
    await render(<template><ContextMenuCheckboxes /></template>)
    const menu = new ContextMenuHarness()
    await menu.open()
    await menu
      .read('items')
      .should.eql(['Show Bookmarks Bar', 'Show Full URLs', 'Show Developer Tools'])
    await the(menu.items.map(item => menu.role(item))).should.eql([
      'menuitemcheckbox',
      'menuitemcheckbox',
      'menuitemcheckbox',
    ])
    await the(menu.items.map(item => menu.isChecked(item))).should.eql([false, false, false])
    await a11yAudit()

    // Nothing keeps their state, so selecting one closes the menu and leaves it unchecked.
    await menu.select('Show Full URLs')
    await menu.read('isOpen').should.be.false()
    await menu.open()
    await menu.read('isChecked', 'Show Full URLs').should.be.false()
    await a11yAudit()
  })
})

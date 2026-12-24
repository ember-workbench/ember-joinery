import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ContextMenuHarness, the } from '@ember-joinery/test-support'
import ContextMenuSubmenu from 'docs-app/examples/context-menu-submenu'

module('Example | context-menu-submenu', function (hooks) {
  setupRenderingTest(hooks)

  test('More Tools opens beside the menu', async function () {
    await render(<template><ContextMenuSubmenu /></template>)
    const menu = new ContextMenuHarness()
    await menu.open()
    await menu.read('items').should.eql(['Copy', 'Cut', 'More Tools'])
    await menu.read('shortcut', 'Copy').should.equal('⌘C')
    const tools = menu.sub('More Tools')
    await tools.open()
    await the(tools.side).should.equal('right')
    await the(tools.items).should.eql([
      'Save Page...',
      'Create Shortcut...',
      'Name Window...',
      'Developer Tools',
      'Delete',
    ])
    await the(tools.separators).should.equal(2)
    await a11yAudit()
    await tools.select('Developer Tools')
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

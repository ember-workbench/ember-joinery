import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ContextMenuHarness, the } from '@ember-joinery/test-support'
import ContextMenuShortcuts from 'docs-app/examples/context-menu-shortcuts'

module('Example | context-menu-shortcuts', function (hooks) {
  setupRenderingTest(hooks)

  test('every item shows its shortcut', async function () {
    await render(<template><ContextMenuShortcuts /></template>)
    const menu = new ContextMenuHarness()
    await menu.open()
    await menu.read('items').should.eql(['Back', 'Forward', 'Reload', 'Save', 'Save As...'])
    await the(menu.items.map(item => menu.shortcut(item))).should.eql([
      '⌘[',
      '⌘]',
      '⌘R',
      '⌘S',
      '⇧⌘S',
    ])
    await menu.read('separators').should.equal(1)
    await a11yAudit()
  })
})

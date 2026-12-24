import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ContextMenuHarness, pressKey, the } from '@ember-joinery/test-support'
import ContextMenuDemo from 'docs-app/examples/context-menu-demo'

module('Example | context-menu-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a right click on the dashed area opens a browser-like menu there', async function () {
    await render(<template><ContextMenuDemo /></template>)
    const menu = new ContextMenuHarness()
    await menu.textOf('trigger').should.equal('Right click here Long press here')
    await menu.styleOf('trigger', 'border-style').should.equal('dashed')

    const area = await menu.boxOf('trigger')
    await menu.open({ x: area.left + 20, y: area.top + 20 })
    await menu.read('isShown').should.be.true()
    // w-48
    await menu.styleOf('content', 'width').should.equal('192px')
    await menu
      .read('items')
      .should.eql([
        'Back',
        'Forward',
        'Reload',
        'More Tools',
        'Show Bookmarks',
        'Show Full URLs',
        'Pedro Duarte',
        'Colm Tuite',
      ])
    await menu.read('labels').should.eql(['People'])
    await menu.read('shortcut', 'Back').should.equal('⌘[')
    await menu.read('isDisabled', 'Forward').should.be.true()
    await menu.read('isChecked', 'Show Bookmarks').should.be.true()
    await menu.read('isChecked', 'Show Full URLs').should.be.false()
    await menu.read('isChecked', 'Pedro Duarte').should.be.true()
    await a11yAudit()

    const tools = menu.sub('More Tools')
    await tools.open()
    // w-44
    await menu.styleOf(tools.content, 'width').should.equal('176px')
    await the(tools.items).should.eql([
      'Save Page...',
      'Create Shortcut...',
      'Name Window...',
      'Developer Tools',
      'Delete',
    ])
    await the(tools.variant('Delete')).should.equal('destructive')
    await a11yAudit()

    await pressKey('Escape')
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

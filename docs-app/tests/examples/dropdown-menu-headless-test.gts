import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, pressKey, the } from '@ember-joinery/test-support'
import DropdownMenuHeadless from 'docs-app/examples/dropdown-menu-headless'

module('Example | dropdown-menu-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('ember-primitives’ Menu: items, a separator and a link item, 8px below', async function () {
    await render(<template><DropdownMenuHeadless /></template>)
    const menu = new DropdownMenuHarness()
    await menu.attributeOf('trigger', 'aria-label').should.equal('Options')
    await menu.openWithKeyboard()
    await menu.read('items').should.eql(['Item 1', 'Item 2', 'Item 3'])
    await menu.read('separators').should.equal(1)
    await menu.read('highlighted').should.equal('Item 1')
    await menu.tagNameOf(menu.item('Item 3')).should.equal('a')
    await menu.attributeOf(menu.item('Item 3'), 'href').should.equal('/')
    const trigger = await menu.boxOf('trigger')
    const content = await menu.boxOf('content')
    // @offsetOptions={{8}}
    await the(Math.abs(content.top - trigger.bottom - 8) <= 1).should.be.true()
    await a11yAudit()
    await pressKey('ArrowDown')
    await pressKey('Enter')
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

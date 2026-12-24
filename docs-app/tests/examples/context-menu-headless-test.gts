import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ContextMenuHarness, the } from '@ember-joinery/test-support'
import ContextMenuHeadless from 'docs-app/examples/context-menu-headless'

module('Example | context-menu-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a right click opens the menu at the pointer, with a submenu', async function () {
    await render(<template><ContextMenuHeadless /></template>)
    const menu = new ContextMenuHarness()
    const area = await menu.boxOf('trigger')
    await menu.open({ x: area.left + 30, y: area.top + 30 })
    await menu.read('items').should.eql(['Back', 'Reload', 'More Tools ›'])
    await the(Math.abs((await menu.boxOf('content')).top - (area.top + 30)) <= 1).should.be.true()
    const more = menu.sub('More Tools ›')
    await more.open()
    await the(more.items).should.eql(['Save Page...'])
    await a11yAudit()
    await more.select('Save Page...')
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

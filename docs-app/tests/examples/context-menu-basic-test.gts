import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ContextMenuHarness, pressKey } from '@ember-joinery/test-support'
import ContextMenuBasic from 'docs-app/examples/context-menu-basic'

module('Example | context-menu-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('Back, a disabled Forward, and Reload', async function () {
    await render(<template><ContextMenuBasic /></template>)
    const menu = new ContextMenuHarness()
    await menu.open()
    await menu.read('items').should.eql(['Back', 'Forward', 'Reload'])
    await menu.read('isDisabled', 'Forward').should.be.true()
    await a11yAudit()
    await pressKey('ArrowDown')
    await pressKey('ArrowDown')
    // past Forward
    await menu.read('highlighted').should.equal('Reload')
    await pressKey('Enter')
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

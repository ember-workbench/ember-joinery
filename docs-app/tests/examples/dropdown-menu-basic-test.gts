import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, pressKey } from '@ember-joinery/test-support'
import DropdownMenuBasic from 'docs-app/examples/dropdown-menu-basic'

module('Example | dropdown-menu-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('a labelled group, a separator, and a disabled item the keys pass over', async function () {
    await render(<template><DropdownMenuBasic /></template>)
    const menu = new DropdownMenuHarness()
    await menu.open()
    await menu.read('labels').should.eql(['My Account'])
    await menu
      .read('items')
      .should.eql(['Profile', 'Billing', 'Settings', 'GitHub', 'Support', 'API'])
    await menu.read('separators').should.equal(1)
    await menu.read('isDisabled', 'API').should.be.true()
    await a11yAudit()

    await pressKey('ArrowUp')
    // from the menu, ArrowUp skips the disabled last item
    await menu.read('highlighted').should.equal('Support')
    await menu.select('GitHub')
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

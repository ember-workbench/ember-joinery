import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, typeKeys, pressKey } from '@ember-joinery/test-support'
import DropdownMenuRadioIcons from 'docs-app/examples/dropdown-menu-radio-icons'

module('Example | dropdown-menu-radio-icons', function (hooks) {
  setupRenderingTest(hooks)

  test('a payment method, chosen from radio items with icons', async function () {
    await render(<template><DropdownMenuRadioIcons /></template>)
    const menu = new DropdownMenuHarness()
    await menu.openWithKeyboard()
    // min-w-56
    await menu.styleOf('content', 'min-width').should.equal('224px')
    await menu.read('labels').should.eql(['Select Payment Method'])
    await menu.read('items').should.eql(['Credit Card', 'PayPal', 'Bank Transfer'])
    await menu.read('isChecked', 'Credit Card').should.be.true()
    await a11yAudit()

    await typeKeys('b')
    // typing goes to it
    await menu.read('highlighted').should.equal('Bank Transfer')
    await pressKey('Enter')
    await menu.open()
    await menu.read('isChecked', 'Bank Transfer').should.be.true()
    await menu.read('isChecked', 'Credit Card').should.be.false()
    await a11yAudit()
  })
})

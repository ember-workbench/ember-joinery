import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, the } from '@ember-joinery/test-support'
import DropdownMenuRadioGroup from 'docs-app/examples/dropdown-menu-radio-group'

module('Example | dropdown-menu-radio-group', function (hooks) {
  setupRenderingTest(hooks)

  test('one panel position checked at a time', async function () {
    await render(<template><DropdownMenuRadioGroup /></template>)
    const menu = new DropdownMenuHarness()
    await menu.open()
    // w-32
    await menu.styleOf('content', 'width').should.equal('128px')
    await menu.read('labels').should.eql(['Panel Position'])
    await menu.read('items').should.eql(['Top', 'Bottom', 'Right'])
    await menu.read('role', 'Top').should.equal('menuitemradio')
    await the(menu.items.map(item => menu.isChecked(item))).should.eql([false, true, false])
    await a11yAudit()

    await menu.select('Right')
    await menu.open()
    await the(menu.items.map(item => menu.isChecked(item))).should.eql([false, false, true])
    await a11yAudit()
  })
})

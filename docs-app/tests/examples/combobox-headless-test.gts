import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ComboboxHarness } from '@ember-joinery/test-support'
import ComboboxHeadless from 'docs-app/examples/combobox-headless'

module('Example | combobox-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('the headless combobox filters the fruits as you type', async function () {
    await render(<template><ComboboxHeadless /></template>)
    const combobox = new ComboboxHarness()
    await combobox.read('label').should.equal('Fruit')
    await combobox.type('b')
    await combobox.read('items').should.eql(['Banana', 'Blueberry'])
    await combobox.read('highlighted').should.equal('Banana')
    await combobox.pressKey('ArrowDown')
    await combobox.pressKey('Enter')
    await combobox.read('inputValue').should.equal('Blueberry')
    await combobox.type('x')
    await combobox.read('emptyText').should.equal('No fruit matches.')
    await a11yAudit()
  })
})

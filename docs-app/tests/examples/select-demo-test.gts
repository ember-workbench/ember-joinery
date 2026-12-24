import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SelectHarness } from '@ember-joinery/test-support'
import SelectDemo from 'docs-app/examples/select-demo'

module('Example | select-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a fruit is chosen from the Fruits group', async function () {
    await render(<template><SelectDemo /></template>)
    const select = new SelectHarness()
    await select.read('valueText').should.equal('Select a fruit')
    await select.read('isPlaceholder').should.be.true()
    await select.read('label').should.equal('Fruit')

    await select.open()
    await select.read('isShown').should.be.true()
    await select.read('position').should.equal('item-aligned')
    await select.read('groups').should.eql(['Fruits'])
    await select
      .read('optionTexts')
      .should.eql(['Apple', 'Banana', 'Blueberry', 'Grapes', 'Pineapple'])
    // the first option, with nothing chosen
    await select.isFocusedAt(select.option('apple')).should.be.true()
    await a11yAudit()

    await select.pressOption('blueberry')
    await select.read('isOpen').should.be.false()
    await select.read('value').should.equal('blueberry')
    await select.read('valueText').should.equal('Blueberry')
    await select.read('isFocused').should.be.true()
    await a11yAudit()
  })
})

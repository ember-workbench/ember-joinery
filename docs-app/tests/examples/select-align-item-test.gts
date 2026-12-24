import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, SelectHarness, SwitchHarness } from '@ember-joinery/test-support'
import SelectAlignItem from 'docs-app/examples/select-align-item'

module('Example | select-align-item', function (hooks) {
  setupRenderingTest(hooks)

  test('the switch moves the list between over the trigger and below it', async function () {
    await render(<template><SelectAlignItem /></template>)
    const field = new FieldHarness()
    await field.read('label').should.equal('Align Item')
    await field.read('description').should.equal('Toggle to align the item with the trigger.')
    await field.read('orientation').should.equal('horizontal')
    const toggle = new SwitchHarness()
    await toggle.read('isChecked').should.be.true()
    await toggle.read('label').should.equal('Align Item')

    const select = new SelectHarness()
    await select.read('valueText').should.equal('Banana')
    await select.open()
    // the chosen item over the trigger
    await select.read('position').should.equal('item-aligned')
    await select.isFocusedAt(select.option('banana')).should.be.true()
    await a11yAudit()
    await select.pressEscape()

    await toggle.click()
    await toggle.read('isChecked').should.be.false()
    await select.open()
    // below the trigger
    await select.read('position').should.equal('popper')
    await select.read('side').should.equal('bottom')
    await select.pressOption('grapes')
    await select.read('valueText').should.equal('Grapes')
    await a11yAudit()
  })
})

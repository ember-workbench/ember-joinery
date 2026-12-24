import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, InputHarness, SelectHarness } from '@ember-joinery/test-support'
import ButtonGroupSelect from 'docs-app/examples/button-group-select'

module('Example | button-group-select', function (hooks) {
  setupRenderingTest(hooks)

  test('a currency select joined to an amount, and a send button', async function () {
    await render(<template><ButtonGroupSelect /></template>)
    const select = new SelectHarness()
    const amount = new InputHarness()
    await select.read('valueText').should.equal('$')
    await amount.read('placeholder').should.equal('10.00')

    // The select's trigger is inside its root, which the group's rules reach through.
    // joined to the input
    await select.styleOf('trigger', 'border-top-right-radius').should.equal('0px')
    await amount.styleOf('element', 'border-top-left-radius').should.equal('0px')
    await amount.styleOf('element', 'border-left-width').should.equal('0px')
    await amount.styleOf('element', 'border-top-right-radius').should.not.equal('0px')

    const [, send] = new ButtonGroupHarness().groups
    await send!.buttons[0]!.read('label').should.equal('Send')

    await select.open()
    await select.read('optionTexts').should.eql(['$ US Dollar', '€ Euro', '£ British Pound'])
    await a11yAudit()

    await select.select('€')
    await select.read('value').should.equal('€')
    await select.read('valueText').should.equal('€')
    await amount.fillIn('25.00')
    await amount.read('value').should.equal('25.00')
    await a11yAudit()
  })
})

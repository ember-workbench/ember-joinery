import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, PopoverHarness } from '@ember-joinery/test-support'
import PopoverBasic from 'docs-app/examples/popover-basic'

module('Example | popover-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('the button opens a popover with a title and a description, at its start', async function () {
    await render(<template><PopoverBasic /></template>)
    const popover = new PopoverHarness()
    const button = new ButtonHarness()
    await button.read('label').should.equal('Open Popover')
    await button.read('variant').should.equal('outline')
    await popover.read('isOpen').should.be.false()

    await button.click()
    await popover.read('isOpen').should.be.true()
    // its title names it
    await popover.read('label').should.equal('Dimensions')
    await popover.read('description').should.equal('Set the dimensions for the layer.')
    await popover.read('align').should.equal('start')
    await a11yAudit()

    await popover.pressEscape()
    await popover.read('isOpen').should.be.false()
    // focus is back on the button
    await button.read('isFocused').should.be.true()
    await a11yAudit()
  })
})

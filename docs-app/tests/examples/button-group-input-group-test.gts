import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, InputGroupHarness, TooltipHarness, the } from '@ember-joinery/test-support'
import ButtonGroupInputGroup from 'docs-app/examples/button-group-input-group'

module('Example | button-group-input-group', function (hooks) {
  setupRenderingTest(hooks)

  test('voice mode: the addon button toggles, and the input waits', async function () {
    await render(<template><ButtonGroupInputGroup /></template>)
    const message = new InputGroupHarness()
    const voice = message.find(ButtonHarness)
    const tooltip = new TooltipHarness()
    await tooltip.read('trigger').should.equal(voice.element)
    await message.read('placeholder').should.equal('Send a message...')
    await voice.read('isPressed').should.be.false()
    // the group's --radius makes it a pill
    await the(
      parseFloat(await message.styleOf('element', 'border-top-left-radius')) > 100,
    ).should.be.true()

    await tooltip.hover()
    await tooltip.read('text').should.equal('Voice Mode')
    await a11yAudit()

    await voice.click()
    await voice.read('isPressed').should.be.true()
    await message.read('isDisabled').should.be.true()
    await message.read('placeholder').should.equal('Record and send audio...')
    await a11yAudit()
  })
})

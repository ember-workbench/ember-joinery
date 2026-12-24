import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, TooltipHarness } from '@ember-joinery/test-support'
import TooltipDemo from 'docs-app/examples/tooltip-demo'

module('Example | tooltip-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('resting the pointer on the button shows its tooltip, which describes it', async function () {
    await render(<template><TooltipDemo /></template>)
    const tooltip = new TooltipHarness()
    const button = new ButtonHarness()
    await tooltip.read('trigger').should.equal(button.element)
    await tooltip.read('isOpen').should.be.false()

    await tooltip.hover()
    await tooltip.read('isOpen').should.be.true()
    await tooltip.read('text').should.equal('Add to library')
    // a screen reader hears it with the button
    await tooltip.read('description').should.equal('Add to library')
    await tooltip.read('side').should.equal('top')
    await a11yAudit()

    await tooltip.unhover()
    await tooltip.read('isOpen').should.be.false()

    await tooltip.focus()
    // focus shows it too
    await tooltip.read('isOpen').should.be.true()
    await tooltip.pressEscape()
    await tooltip.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

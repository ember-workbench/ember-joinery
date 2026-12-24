import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, TooltipHarness } from '@ember-joinery/test-support'
import TooltipDisabled from 'docs-app/examples/tooltip-disabled'

module('Example | tooltip-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('a disabled button shows a tooltip through the span around it', async function () {
    await render(<template><TooltipDisabled /></template>)
    const tooltip = new TooltipHarness()
    const button = new ButtonHarness()
    await button.read('isDisabled').should.be.true()
    // the span is the trigger
    await tooltip.tagNameOf('trigger').should.equal('span')
    // the disabled button lets the pointer through to it
    await button.styleOf('element', 'pointer-events').should.equal('none')

    await tooltip.hover()
    await tooltip.read('isOpen').should.be.true()
    await tooltip.read('text').should.equal('This feature is currently unavailable')
    await a11yAudit()
  })
})

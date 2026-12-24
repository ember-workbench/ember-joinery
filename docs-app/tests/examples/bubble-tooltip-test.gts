import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BubbleHarness, ButtonHarness, TooltipHarness } from '@ember-joinery/test-support'
import BubbleTooltip from 'docs-app/examples/bubble-tooltip'

module('Example | bubble-tooltip', function (hooks) {
  setupRenderingTest(hooks)

  test("a check in the bubble's reactions shows when the message was read", async function () {
    await render(<template><BubbleTooltip /></template>)
    const [question, answer] = BubbleHarness.findAll()
    await question!.read('variant').should.equal('secondary')
    await answer!.read('text').should.equal('Yes, removed it from the registry.')
    // p-0
    await answer!.styleOf('reactions', 'padding-top').should.equal('0px')

    const read = answer!.find(ButtonHarness)
    await read.read('label').should.equal('Read')
    await read.read('size').should.equal('icon-xs')
    const tooltip = new TooltipHarness()
    await tooltip.read('trigger').should.equal(read.element)

    await tooltip.hover()
    await tooltip.read('isOpen').should.be.true()
    await tooltip.read('text').should.equal('Read on Jan 5, 2026 at 4:32 PM')
    await tooltip.read('description').should.equal('Read on Jan 5, 2026 at 4:32 PM')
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

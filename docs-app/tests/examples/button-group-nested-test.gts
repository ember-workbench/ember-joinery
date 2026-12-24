import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonGroupHarness,
  InputGroupHarness,
  TooltipHarness,
  the,
} from '@ember-joinery/test-support'
import ButtonGroupNested from 'docs-app/examples/button-group-nested'

module('Example | button-group-nested', function (hooks) {
  setupRenderingTest(hooks)

  test('a button and an input group, spaced, the addon with a tooltip', async function () {
    await render(<template><ButtonGroupNested /></template>)
    const outer = new ButtonGroupHarness()
    await outer.read('groups').should.have.length(2)
    await outer.styleOf('element', 'column-gap').should.equal('8px')
    const message = new InputGroupHarness()
    await message.read('placeholder').should.equal('Send a message...')

    // The addon is the tooltip's trigger, inside the tooltip's root (so it is the tooltip's
    // part, not the input group's); the input still narrows its padding beside it, as beside
    // an addon of its own.
    const tooltip = new TooltipHarness()
    await the(tooltip.trigger.dataset['slot']).should.equal('input-group-addon')
    await the(tooltip.trigger.dataset['align']).should.equal('inline-end')
    // pe-1.5
    await message.styleOf('control', 'padding-right').should.equal('6px')
    await tooltip.hover()
    await tooltip.read('text').should.equal('Voice Mode')
    await a11yAudit()
  })
})

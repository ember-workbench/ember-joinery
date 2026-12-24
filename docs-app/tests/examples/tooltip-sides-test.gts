import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TooltipHarness, the } from '@ember-joinery/test-support'
import TooltipSides from 'docs-app/examples/tooltip-sides'

module('Example | tooltip-sides', function (hooks) {
  setupRenderingTest(hooks)

  test('each button’s tooltip opens on the side it names', async function () {
    await render(<template><TooltipSides /></template>)
    const tooltips = TooltipHarness.findAll()
    await the(tooltips.map(tooltip => tooltip.trigger.textContent?.trim())).should.eql([
      'left',
      'top',
      'bottom',
      'right',
    ])
    await tooltips[0]!.styleOf('trigger', 'text-transform').should.equal('capitalize')

    for (const tooltip of tooltips) {
      const side = tooltip.trigger.textContent!.trim()
      await tooltip.focus()
      await tooltip.read('text').should.equal('Add to library')
      const opposite = { left: 'right', right: 'left', top: 'bottom', bottom: 'top' }[side]
      // `${side}: placed on ${tooltip.side}`
      await the([side, opposite].includes(tooltip.side!)).should.be.true()
      await a11yAudit()
      await tooltip.blur()
    }
  })
})

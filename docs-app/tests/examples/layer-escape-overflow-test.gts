import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { isInTopLayer, placementOf, pressOutside, the } from '@ember-joinery/test-support'
import LayerEscapeOverflow from 'docs-app/examples/layer-escape-overflow'
import { ClippingCardHarness } from 'docs-app/tests/helpers/harnesses/examples/layer-escape-overflow'

module('Example | layer-escape-overflow', function (hooks) {
  setupRenderingTest(hooks)

  test('the popover shows above the card that would clip it', async function () {
    await render(<template><LayerEscapeOverflow /></template>)
    const card = new ClippingCardHarness()
    await card.read('popover').should.be.null()

    await card.toggle()
    const popover = card.popover!
    // in the top layer
    await the(isInTopLayer(popover)).should.be.true()
    // it reaches past the bottom of the card, unclipped
    const box = await card.boxOf('popover')
    await the(box.bottom > (await card.boxOf()).bottom).should.be.true()
    // below its button
    await the(placementOf(popover).side).should.equal('bottom')

    await pressOutside()
    // a press outside closes it
    await card.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SliderHarness, the } from '@ember-joinery/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import SliderRtl from 'docs-app/examples/slider-rtl'

module('Example | slider-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the range fills from the right and the left arrow steps up', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><SliderRtl /></DirectionProvider>
      </template>,
    )
    const slider = new SliderHarness()
    const root = await slider.boxOf()
    const range = await slider.boxOf(slider.part('range'))
    // the range starts on the right
    await the(Math.abs(root.right - range.right) < 1).should.be.true()
    // and stops short of the left
    await the(range.left > root.left).should.be.true()
    await slider.press('ArrowLeft')
    await slider.read('value').should.eql([76])
    await a11yAudit()
  })
})

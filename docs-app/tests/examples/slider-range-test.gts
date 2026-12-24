import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SliderHarness } from '@ember-joinery/test-support'
import SliderRange from 'docs-app/examples/slider-range'

module('Example | slider-range', function (hooks) {
  setupRenderingTest(hooks)

  test('two thumbs make a range, stepping by five', async function () {
    await render(<template><SliderRange /></template>)
    const slider = new SliderHarness()
    await slider.read('value').should.eql([25, 50])
    await slider.read('labels').should.eql(['Minimum', 'Maximum'])
    await slider.press('ArrowRight', { thumb: 0 })
    await slider.read('value').should.eql([30, 50])
    await slider.press('ArrowLeft', { thumb: 1 })
    await slider.read('value').should.eql([30, 45])
    await a11yAudit()
  })
})

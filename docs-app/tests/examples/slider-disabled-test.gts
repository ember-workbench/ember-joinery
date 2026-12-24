import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SliderHarness } from '@ember-joinery/test-support'
import SliderDisabled from 'docs-app/examples/slider-disabled'

module('Example | slider-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('a disabled slider, out of the tab order', async function () {
    await render(<template><SliderDisabled /></template>)
    const slider = new SliderHarness()
    await slider.read('isDisabled').should.be.true()
    await slider.read('value').should.eql([50])
    await slider.attributeOf(slider.thumb(), 'tabindex').should.be.null()
    await slider.slideTo(90)
    // a press on it does nothing
    await slider.read('value').should.eql([50])
    await a11yAudit()
  })
})

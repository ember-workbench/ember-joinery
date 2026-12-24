import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SliderHarness } from '@ember-joinery/test-support'
import SliderMultiple from 'docs-app/examples/slider-multiple'

module('Example | slider-multiple', function (hooks) {
  setupRenderingTest(hooks)

  test('three thumbs, stepping by ten', async function () {
    await render(<template><SliderMultiple /></template>)
    const slider = new SliderHarness()
    await slider.read('value').should.eql([10, 20, 70])
    await slider.read('labels').should.eql(['Value 1 of 3', 'Value 2 of 3', 'Value 3 of 3'])
    await slider.press('ArrowUp', { thumb: 1 })
    await slider.read('value').should.eql([10, 30, 70])
    await slider.press('End', { thumb: 2 })
    await slider.read('value').should.eql([10, 30, 100])
    await a11yAudit()
  })
})

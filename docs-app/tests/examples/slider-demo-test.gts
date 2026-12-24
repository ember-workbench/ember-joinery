import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SliderHarness } from '@ember-joinery/test-support'
import SliderDemo from 'docs-app/examples/slider-demo'

module('Example | slider-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('one thumb at 75, which the arrow keys step by one', async function () {
    await render(<template><SliderDemo /></template>)
    const slider = new SliderHarness()
    await slider.read('value').should.eql([75])
    await slider.read('max').should.equal(100)
    // named, though upstream names it nothing
    await slider.read('labels').should.eql(['Value'])
    await slider.press('ArrowRight')
    await slider.read('value').should.eql([76])
    await slider.press('Home')
    await slider.read('value').should.eql([0])
    await a11yAudit()
  })
})

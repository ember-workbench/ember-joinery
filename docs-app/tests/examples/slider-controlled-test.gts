import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { LabelHarness, SliderHarness } from '@ember-joinery/test-support'
import SliderControlled from 'docs-app/examples/slider-controlled'
import { Example } from 'docs-app/tests/helpers/harnesses/examples/slider-controlled'

module('Example | slider-controlled', function (hooks) {
  setupRenderingTest(hooks)

  test('the parent owns the range, and shows it beside the label', async function () {
    await render(<template><SliderControlled /></template>)
    const slider = new SliderHarness()
    const label = new LabelHarness()
    const example = new Example()

    await label.read('text').should.equal('Temperature')
    // it shows @value
    await slider.read('value').should.eql([0.3, 0.7])
    await slider.read('min').should.equal(0)
    await slider.read('max').should.equal(1)
    await slider.read('labels').should.eql(['Minimum', 'Maximum'])
    await example.textOf('shown').should.equal('0.3, 0.7')

    await slider.press('ArrowRight', { thumb: 0 })
    // a step of 0.1, rounded to it
    await slider.read('value').should.eql([0.4, 0.7])
    // the parent hears it
    await example.textOf('shown').should.equal('0.4, 0.7')

    await slider.press('End')
    await slider.read('value').should.eql([0.4, 1])
    await example.textOf('shown').should.equal('0.4, 1')
    await a11yAudit()
  })
})

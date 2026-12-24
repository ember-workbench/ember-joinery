import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import FormwrightSlider from 'docs-app/examples/formwright-slider'
import { HintedSliderField } from 'docs-app/tests/helpers/harnesses/examples/formwright-slider'

class FiltersForm extends FormHarness {
  static override formName = 'filters'
  @field(HintedSliderField) declare volume: HintedSliderField
  @field(HintedSliderField) declare price: HintedSliderField
}

module('Example | formwright-slider', function (hooks) {
  setupRenderingTest(hooks)

  test('a slider stores a number, and a range one number for each thumb', async function () {
    await render(<template><FormwrightSlider /></template>)
    const filters = new FiltersForm()
    await the(filters.volume.value).should.eql([50])
    await filters.volume.slider.read('labels').should.eql(['Volume'])
    await the(filters.volume.hint).should.equal('Turn it up in steps of ten.')
    for (const thumb of filters.volume.slider.thumbs) {
      // its hint describes it
      await filters.volume.slider
        .attributeOf(thumb, 'aria-describedby')
        .should.equal(filters.volume.hintId)
    }
    await filters.volume.press('ArrowRight')
    // in steps of ten
    await the(filters.volume.value).should.eql([60])
    await the(filters.volume.isDirty).should.be.true()

    await the(filters.price.value).should.eql([200, 800])
    await filters.price.slider.read('labels').should.eql(['Price, Minimum', 'Price, Maximum'])
    for (const thumb of filters.price.slider.thumbs) {
      await filters.price.slider
        .attributeOf(thumb, 'aria-describedby')
        .should.equal(filters.price.hintId)
    }
    await filters.price.press('End', 1)
    await the(filters.price.value).should.eql([200, 1000])
    await a11yAudit()
  })
})

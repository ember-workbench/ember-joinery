import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, SliderHarness } from '@ember-joinery/test-support'
import FieldSlider from 'docs-app/examples/field-slider'

module('Example | field-slider', function (hooks) {
  setupRenderingTest(hooks)

  test('a titled price range, whose description follows its two thumbs', async function () {
    await render(<template><FieldSlider /></template>)
    const field = new FieldHarness()
    const price = field.find(SliderHarness)

    await field.read('title').should.equal('Price Range')
    await field.read('description').should.equal('Set your budget range ($200 - 800).')
    await price.read('value').should.eql([200, 800])
    await price.read('max').should.equal(1000)
    await price.read('labels').should.eql(['Minimum', 'Maximum'])
    await price.attributeOf('element', 'role').should.equal('group')
    await price.attributeOf('element', 'aria-label').should.equal('Price Range')

    await price.focus(0)
    await price.press('ArrowRight')
    // in steps of 10
    await price.read('value').should.eql([210, 800])
    await field.read('description').should.equal('Set your budget range ($210 - 800).')

    await price.press('End', { thumb: 1 })
    await price.read('value').should.eql([210, 1000])
    await field.read('description').should.equal('Set your budget range ($210 - 1000).')
    await a11yAudit()
  })
})

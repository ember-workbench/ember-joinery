import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ProgressHarness, SliderHarness } from '@ember-joinery/test-support'
import ProgressControlled from 'docs-app/examples/progress-controlled'

module('Example | progress-controlled', function (hooks) {
  setupRenderingTest(hooks)

  test('the slider sets the bar', async function () {
    await render(<template><ProgressControlled /></template>)
    const progress = new ProgressHarness()
    const slider = new SliderHarness()

    await progress.read('value').should.equal(50)
    await progress.read('label').should.equal('Progress')
    await slider.read('value').should.eql([50])
    await slider.read('labels').should.eql(['Value'])

    await slider.press('ArrowRight')
    await slider.read('value').should.eql([51])
    // the bar follows the slider
    await progress.read('value').should.equal(51)

    await slider.press('PageUp')
    await progress.read('value').should.equal(61)
    await progress.read('valueText').should.equal('61%')

    await slider.slideTo(25)
    // a press a quarter of the way along
    await progress.read('value').should.equal(25)
    await progress.attributeOf('indicator', 'style').should.equal('transform: translateX(-75%)')
    await a11yAudit()
  })
})

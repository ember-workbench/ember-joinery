import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SliderHarness } from '@ember-joinery/test-support'
import SliderVertical from 'docs-app/examples/slider-vertical'

module('Example | slider-vertical', function (hooks) {
  setupRenderingTest(hooks)

  test('two vertical sliders, which up and down move', async function () {
    await render(<template><SliderVertical /></template>)
    const [first, second] = SliderHarness.findAll()
    await first!.read('orientation').should.equal('vertical')
    await second!.read('orientation').should.equal('vertical')
    await first!.read('value').should.eql([50])
    await second!.read('value').should.eql([25])
    await first!.attributeOf(first!.thumb(), 'aria-orientation').should.equal('vertical')
    await first!.press('ArrowUp')
    await first!.read('value').should.eql([51])
    await second!.press('ArrowDown')
    await second!.read('value').should.eql([24])
    await a11yAudit()
  })
})

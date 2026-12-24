import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToolbarHarness, the } from '@ember-joinery/test-support'
import ToolbarThirds from 'docs-app/examples/toolbar-thirds'

module('Example | toolbar-thirds', function (hooks) {
  setupRenderingTest(hooks)

  test("a window's toolbar in thirds, with the views centred", async function () {
    await render(<template><ToolbarThirds /></template>)
    const toolbar = new ToolbarHarness()
    await toolbar.read('size').should.equal('lg')
    await toolbar.read('labels').should.eql(['Back', 'Day', 'Week', 'Month', 'Search', 'Inspector'])
    const middle = ({ left, right }: DOMRect) => (left + right) / 2
    const center = await toolbar.boxOf(toolbar.part('center'))
    const whole = await toolbar.boxOf()
    // the centre third is in the middle
    await the(Math.abs(middle(center) - middle(whole)) < 2).should.be.true()
    await toolbar.textOf(toolbar.part('leading')).should.include('March 2026')
    await a11yAudit()
  })
})

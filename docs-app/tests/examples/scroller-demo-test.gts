import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import ScrollerDemo from 'docs-app/examples/scroller-demo'
import { ScrollerDemoHarness } from 'docs-app/tests/helpers/harnesses/examples/scroller-demo'

module('Example | scroller-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the four buttons scroll the box to each edge', async function () {
    await render(<template><ScrollerDemo /></template>)
    const demo = new ScrollerDemoHarness()
    const { scroller } = demo
    await the(scroller.isAtTop && scroller.isAtLeft).should.be.true()
    await demo.attributeOf(demo.button('right'), 'aria-label').should.equal('Scroll to the right')

    // The box scrolls smoothly (its CSS); each click waits for the scroll to end.
    await demo.scrollTo('right')
    // right
    await the(scroller.isAtRight && scroller.isAtTop).should.be.true()
    await demo.scrollTo('left')
    // left
    await scroller.read('isAtLeft').should.be.true()
    await demo.scrollTo('bottom')
    // down
    await the(scroller.isAtBottom && scroller.isAtLeft).should.be.true()
    await demo.scrollTo('right')
    // and right, staying at the bottom
    await the(scroller.isAtBottom && scroller.isAtRight).should.be.true()
    await demo.scrollTo('top')
    // up
    await the(scroller.isAtTop && scroller.isAtRight).should.be.true()
    await a11yAudit()
  })
})

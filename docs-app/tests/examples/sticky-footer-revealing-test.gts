import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import StickyFooterRevealing from 'docs-app/examples/sticky-footer-revealing'
import { RevealingDemoHarness } from 'docs-app/tests/helpers/harnesses/examples/sticky-footer-revealing'

module('Example | sticky-footer-revealing', function (hooks) {
  setupRenderingTest(hooks)

  test('the footer sticks above the site-wide one, and rises to its place once scrolled to', async function () {
    await render(<template><StickyFooterRevealing /></template>)
    const demo = new RevealingDemoHarness()
    const { layout } = demo
    await demo.add(30)
    await layout.read('overflows').should.be.true()
    // stuck to the bottom while the content scrolls
    await layout.read('isFooterVisible').should.be.true()
    const stuck = demo.footerRaised

    await layout.scrollToEnd()
    // at the end, it sits higher: in its own place
    await the(demo.footerRaised > stuck).should.be.true()
    await layout
      .textOf('footer')
      .should.include('some information can be hidden until scrolled to.')
    await a11yAudit()
  })
})

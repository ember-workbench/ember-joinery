import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import StickyFooterDemo from 'docs-app/examples/sticky-footer-demo'
import { DemoHarness } from 'docs-app/tests/helpers/harnesses/examples/sticky-footer-demo'

module('Example | sticky-footer-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the footer stays at the bottom until the content pushes it down', async function () {
    await render(<template><StickyFooterDemo /></template>)
    const demo = new DemoHarness()
    const { layout } = demo
    await layout.textOf('footer').should.equal('This is the footer')
    // little content: at the bottom
    await layout.read('isFooterAtBottom').should.be.true()

    await demo.add(30)
    // a lot of content
    await layout.read('overflows').should.be.true()
    // the footer is below it
    await layout.read('isFooterVisible').should.be.false()
    await layout.scrollToEnd()
    // until scrolled to
    await layout.read('isFooterAtBottom').should.be.true()

    await layout.scrollToTop()
    await demo.remove(30)
    // back at the bottom
    await layout.read('isFooterAtBottom').should.be.true()
    await a11yAudit()
  })
})

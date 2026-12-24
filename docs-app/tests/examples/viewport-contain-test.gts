import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, scrollIntoView, the } from '@ember-joinery/test-support'
import ViewportContain from 'docs-app/examples/viewport-contain'

class ScrollerHarness extends Harness {
  static component = 'scroller'

  get placeholder() {
    return this.queryPart('placeholder')
  }

  get content() {
    return this.queryPart('content')
  }

  async scrollDown() {
    await scrollIntoView(this.part('placeholder'))
  }

  async scrollToTop() {
    await scrollIntoView(this.part('top'))
  }
}

module('Example | viewport-contain', function (hooks) {
  setupRenderingTest(hooks)

  test('the content renders inside the placeholder, which stays', async function () {
    await render(<template><ViewportContain /></template>)
    const scroller = new ScrollerHarness()
    await scroller.scrollToTop()
    // an empty div, to be watched
    await the(scroller.placeholder?.tagName).should.equal('DIV')
    // nothing rendered below the fold
    await scroller.read('content').should.be.null()

    await scroller.scrollDown()
    await the(scroller.content!.textContent!.includes('Content in contain mode')).should.be.true()
    // inside the placeholder
    await the(scroller.placeholder!.contains(scroller.content)).should.be.true()

    await scroller.scrollToTop()
    // and it stays
    await scroller.read('content').should.not.be.null()
    await a11yAudit()
  })
})

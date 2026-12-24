import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, scrollIntoView, the } from '@ember-joinery/test-support'
import ViewportReplace from 'docs-app/examples/viewport-replace'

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

module('Example | viewport-replace', function (hooks) {
  setupRenderingTest(hooks)

  test('the content takes the place of the placeholder', async function () {
    await render(<template><ViewportReplace /></template>)
    const scroller = new ScrollerHarness()
    await scroller.scrollToTop()
    // a placeholder, to be watched
    await scroller.read('placeholder').should.not.be.null()
    // nothing rendered below the fold
    await scroller.read('content').should.be.null()

    await scroller.scrollDown()
    await the(
      scroller.content!.textContent!.includes('This replaces the placeholder'),
    ).should.be.true()
    // the placeholder went
    await scroller.read('placeholder').should.be.null()

    await scroller.scrollToTop()
    // and the content stays
    await scroller.read('content').should.not.be.null()
    await a11yAudit()
  })
})

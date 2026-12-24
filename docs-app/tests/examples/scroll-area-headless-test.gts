import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ScrollAreaHarness, the } from '@ember-joinery/test-support'
import ScrollAreaHeadless from 'docs-app/examples/scroll-area-headless'

module('Example | scroll-area-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('the scrollbar shows because the list overflows, and the thumb drags', async function () {
    await render(<template><ScrollAreaHeadless /></template>)
    const releases = new ScrollAreaHarness()
    // @type="auto": shown without hovering
    await releases.read('isScrollbarVisible').should.be.true()
    await releases.read('scrollTop').should.equal(0)
    await releases.dragThumb('vertical', 40)
    // dragging the thumb scrolls the list
    await the(releases.scrollTop > 0).should.be.true()
    await a11yAudit()
  })
})

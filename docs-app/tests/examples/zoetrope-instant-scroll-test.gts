/* global ScrollToOptions -- a DOM type, which ESLint's browser globals don't list */
import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ZoetropeHarness, the } from '@ember-joinery/test-support'
import ZoetropeInstantScroll from 'docs-app/examples/zoetrope-instant-scroll'

module('Example | zoetrope-instant-scroll', function (hooks) {
  setupRenderingTest(hooks)

  test('a click scrolls at once', async function () {
    await render(<template><ZoetropeInstantScroll /></template>)
    const zoetrope = new ZoetropeHarness()
    const track = zoetrope.scroller
    const behaviors: string[] = []
    const scrolled: boolean[] = []
    const scrollBy = track.scrollBy.bind(track)
    track.scrollBy = ((options: ScrollToOptions) => {
      behaviors.push(String(options.behavior))
      scrollBy(options)
      // Instant: it is there before the click is over.
      scrolled.push(track.scrollLeft > 0)
    }) as typeof track.scrollBy

    await zoetrope.locate(zoetrope.rightButton!).click()
    await the(behaviors).should.eql(['instant'])
    // already scrolled
    await the(scrolled).should.eql([true])
    await a11yAudit()
  })
})

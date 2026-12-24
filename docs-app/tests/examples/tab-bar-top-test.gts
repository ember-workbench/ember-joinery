import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabBarHarness, the } from '@ember-joinery/test-support'
import TabBarTop from 'docs-app/examples/tab-bar-top'

/** The tab bar: a page object, with what comes first in its parent. */
class TopTabBar extends TabBarHarness {
  /** The first element in the bar's parent. */
  get firstInParent(): Element | null {
    return this.element.parentElement!.firstElementChild
  }
}

module('Example | tab-bar-top', function (hooks) {
  setupRenderingTest(hooks)

  test('a centred capsule at the top', async function () {
    await render(<template><TabBarTop /></template>)
    const bar = new TopTabBar()
    await bar.read('placement').should.equal('top')
    await bar.read('variant').should.equal('floating')
    await bar.read('labels').should.eql(['Home', 'Inbox', 'Settings'])
    const nav = await bar.boxOf()
    const surface = await bar.boxOf(bar.part('surface'))
    // centred
    await the(Math.abs(surface.left - nav.left - (nav.right - surface.right)) <= 1).should.be.true()
    // before the list
    await bar.read('firstInParent').should.equal(bar.element)
    await a11yAudit()
  })
})

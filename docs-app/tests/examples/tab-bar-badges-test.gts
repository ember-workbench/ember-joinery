import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabBarHarness } from '@ember-joinery/test-support'
import TabBarBadges from 'docs-app/examples/tab-bar-badges'

/** The tab bar: a page object, with the text that a badge says. */
class BadgedTabBar extends TabBarHarness {
  /** The visually hidden label of the badge on the item with this label. */
  badgeLabel(label: string): HTMLElement | null {
    const item = this.item(label)
    return this.parts('badge-label').find(part => item.contains(part)) ?? null
  }
}

module('Example | tab-bar-badges', function (hooks) {
  setupRenderingTest(hooks)

  test('a count, a text and a dot', async function () {
    await render(<template><TabBarBadges /></template>)
    const bar = new BadgedTabBar()
    await bar.read('labels').should.eql(['Home', 'Inbox', 'Chat', 'Alerts'])
    await bar.read('badgeOf', 'Home').should.be.null()
    await bar.read('badgeOf', 'Inbox').should.equal('3')
    await bar.read('badgeOf', 'Chat').should.equal('99+')
    await bar.read('badgeOf', 'Alerts').should.equal('')
    await bar.textOf(bar.badgeLabel('Chat')).should.equal('More than 99 unread')
    await a11yAudit()
  })
})

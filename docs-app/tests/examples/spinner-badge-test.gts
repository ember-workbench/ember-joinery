import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, SpinnerHarness, the } from '@ember-joinery/test-support'
import SpinnerBadge from 'docs-app/examples/spinner-badge'

module('Example | spinner-badge', function (hooks) {
  setupRenderingTest(hooks)

  test('badges that are loading, each with a spinner before its label', async function () {
    await render(<template><SpinnerBadge /></template>)
    const badges = BadgeHarness.findAll()
    await the(badges.map(badge => [badge.text, badge.variant])).should.eql([
      ['Syncing', 'default'],
      ['Updating', 'secondary'],
      ['Processing', 'outline'],
    ])
    for (const badge of badges) {
      const spinner = badge.find(SpinnerHarness)
      await spinner.read('label').should.equal('Loading')
      const box = await badge.boxOf()
      // `${badge.text}: at the inline start`
      await the((await spinner.boxOf()).left < box.left + box.width / 2).should.be.true()
      // The example's [--radius:1.2rem]: rounded-4xl is --radius × 2.6, more than half the
      // badge's 20px, so it stays a pill.
      await badge.styleOf('element', 'border-top-left-radius').should.equal('49.92px')
    }
    await a11yAudit()
  })
})

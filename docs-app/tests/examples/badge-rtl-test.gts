import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { BadgeHarness, IconHarness, the } from '@ember-joinery/test-support'
import BadgeRtl from 'docs-app/examples/badge-rtl'

module('Example | badge-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the inline start is the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><BadgeRtl /></DirectionProvider>
      </template>,
    )
    const badges = BadgeHarness.findAll()
    await the(badges.map(badge => badge.text)).should.eql([
      'شارة',
      'ثانوي',
      'مدمر',
      'مخطط',
      'متحقق',
      'إشارة مرجعية',
    ])
    const [first, second] = badges
    // the first badge is on the right
    await the((await first!.boxOf()).left > (await second!.boxOf()).left).should.be.true()
    const verified = badges[4]!
    const bookmark = badges[5]!
    for (const [badge, onTheRight] of [
      [verified, true],
      [bookmark, false],
    ] as const) {
      const box = await badge.boxOf()
      const icon = await badge.find(IconHarness).boxOf()
      // `${badge.text}: its icon`
      await the(icon.left > box.left + box.width / 2).should.equal(onTheRight)
    }
    // ps-1.5 is the right
    await verified.styleOf('element', 'padding-right').should.equal('6px')
    // pe-1.5 is the left
    await bookmark.styleOf('element', 'padding-left').should.equal('6px')
    await a11yAudit()
  })
})

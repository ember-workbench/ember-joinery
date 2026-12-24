import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, IconHarness, the } from '@ember-joinery/test-support'
import BadgeIcon from 'docs-app/examples/badge-icon'

module('Example | badge-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('an icon before one label and after the other, with the narrower padding beside it', async function () {
    await render(<template><BadgeIcon /></template>)
    const [verified, bookmark] = BadgeHarness.findAll()
    await verified!.read('text').should.equal('Verified')
    await bookmark!.read('text').should.equal('Bookmark')

    for (const [badge, atTheStart] of [
      [verified!, true],
      [bookmark!, false],
    ] as const) {
      const icon = badge.find(IconHarness)
      // the icon is hidden from assistive technology
      await icon.read('isDecorative').should.be.true()
      // size-3
      await icon.styleOf('element', 'width').should.equal('12px')
      const box = await badge.boxOf()
      const left = (await icon.boxOf()).left < box.left + box.width / 2
      // `${badge.text}: the icon's side`
      await the(left).should.equal(atTheStart)
    }
    await verified!.styleOf('element', 'padding-left').should.equal('6px')
    await bookmark!.styleOf('element', 'padding-right').should.equal('6px')
    await a11yAudit()
  })
})

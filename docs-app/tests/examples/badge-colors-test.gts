import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, the } from '@ember-joinery/test-support'
import BadgeColors from 'docs-app/examples/badge-colors'

/** A badge, and the fill that the default variant's `--primary` gives beside it. */
class ColorBadge extends BadgeHarness {
  get primaryBackground(): string {
    const probe = document.createElement('span')
    probe.style.backgroundColor = 'var(--primary)'
    this.element.after(probe)
    const color = getComputedStyle(probe).backgroundColor
    probe.remove()
    return color
  }
}

module('Example | badge-colors', function (hooks) {
  setupRenderingTest(hooks)

  test('utility classes give each badge its own colours, over the default variant', async function () {
    await render(<template><BadgeColors /></template>)
    const badges = ColorBadge.findAll()
    await the(badges.map(badge => badge.text)).should.eql(['Blue', 'Green', 'Sky', 'Purple', 'Red'])
    const backgrounds = new Set(
      await Promise.all(badges.map(badge => badge.styleOf('element', 'background-color'))),
    )
    // five fills
    await the(backgrounds.size).should.equal(5)
    for (const badge of badges) {
      await badge.read('variant').should.equal('default')
      await badge.classesOf().should.include('jn-badge-variant-default')
    }
    const primary = await badges[0]!.read('primaryBackground')
    // none is the default variant's --primary: the classes win, as they do upstream
    await the(backgrounds.has(primary)).should.be.false()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, the } from '@ember-joinery/test-support'
import BadgeVariants from 'docs-app/examples/badge-variants'

module('Example | badge-variants', function (hooks) {
  setupRenderingTest(hooks)

  test('one badge for each variant @variant names', async function () {
    await render(<template><BadgeVariants /></template>)
    const badges = BadgeHarness.findAll()
    await the(badges.map(badge => [badge.text, badge.variant])).should.eql([
      ['Default', 'default'],
      ['Secondary', 'secondary'],
      ['Destructive', 'destructive'],
      ['Outline', 'outline'],
      ['Ghost', 'ghost'],
    ])
    const [first, , , , ghost] = badges
    // the default is filled, the ghost is not
    await first!
      .styleOf('element', 'background-color')
      .should.not.equal(await ghost!.styleOf('element', 'background-color'))
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, the } from '@ember-joinery/test-support'
import BadgeDemo from 'docs-app/examples/badge-demo'

module('Example | badge-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('four badges, one of each main variant', async function () {
    await render(<template><BadgeDemo /></template>)
    const badges = BadgeHarness.findAll()
    await the(badges.map(badge => badge.text)).should.eql([
      'Badge',
      'Secondary',
      'Destructive',
      'Outline',
    ])
    await the(badges.map(badge => badge.variant)).should.eql([
      'default',
      'secondary',
      'destructive',
      'outline',
    ])
    for (const badge of badges) {
      // styled: h-5
      await badge.styleOf('element', 'height').should.equal('20px')
    }
    await a11yAudit()
  })
})

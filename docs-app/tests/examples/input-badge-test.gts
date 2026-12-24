import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, FieldHarness, InputHarness, the } from '@ember-joinery/test-support'
import InputBadge from 'docs-app/examples/input-badge'

module('Example | input-badge', function (hooks) {
  setupRenderingTest(hooks)

  test('a Beta badge at the far end of the label', async function () {
    await render(<template><InputBadge /></template>)
    const field = new FieldHarness()
    const badge = field.find(BadgeHarness)
    const url = field.find(InputHarness)

    await badge.read('variant').should.equal('secondary')
    await badge.read('text').should.equal('Beta')
    await url.read('type').should.equal('url')
    await url.read('label').should.equal('Webhook URL Beta')
    // ml-auto pushes it to the end
    await the(Math.round((await badge.boxOf()).right)).should.equal(
      Math.round((await field.boxOf('labelElement')).right),
    )
    await a11yAudit()
  })
})

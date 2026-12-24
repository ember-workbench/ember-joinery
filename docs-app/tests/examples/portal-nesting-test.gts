import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import PortalNesting from 'docs-app/examples/portal-nesting'
import { NestingHarness } from 'docs-app/tests/helpers/harnesses/examples/portal-nesting'

module('Example | portal-nesting', function (hooks) {
  setupRenderingTest(hooks)

  test('each layer renders in the nearest target above it', async function () {
    await render(
      <template>
        <div data-test-jn="portal-nesting"><PortalNesting /></div>
      </template>,
    )
    // the first in the top target, each of the others in the target of the layer above it
    await new NestingHarness()
      .read('layers')
      .should.eql(['first layer', 'second layer', 'tooltip / third layer'])
    await a11yAudit()
  })
})

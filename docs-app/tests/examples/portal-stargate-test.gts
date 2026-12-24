import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import PortalStargate from 'docs-app/examples/portal-stargate'
import { StargateHarness } from 'docs-app/tests/helpers/harnesses/examples/portal-stargate'

module('Example | portal-stargate', function (hooks) {
  setupRenderingTest(hooks)

  test('a PortalTarget registered by name, after the portal', async function () {
    await render(
      <template>
        <div data-test-jn="portal-stargate"><PortalStargate /></div>
      </template>,
    )
    const example = new StargateHarness()
    await example.textOf('origin').should.not.include('content')
    // rendered in the target
    await example.textOf('target').should.equal('content')
    await a11yAudit()
  })
})

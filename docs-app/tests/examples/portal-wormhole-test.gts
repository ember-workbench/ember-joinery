import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { waitForObservers } from '@ember-joinery/test-support'
import PortalWormhole from 'docs-app/examples/portal-wormhole'
import { WormholeHarness } from 'docs-app/tests/helpers/harnesses/examples/portal-wormhole'

module('Example | portal-wormhole', function (hooks) {
  setupRenderingTest(hooks)

  test('an id, or a selector, finds an element rendered after the portals', async function () {
    await render(
      <template>
        <div data-test-jn="portal-wormhole"><PortalWormhole /></div>
      </template>,
    )
    await waitForObservers() // the InViewport renders it once in view
    const example = new WormholeHarness()
    // both appended, in order
    await example.textOf('target').should.equal('content extra content')
    await example.textOf('origin').should.not.include('content')
    await a11yAudit()
  })
})

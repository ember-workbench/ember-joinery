import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { currentURL, visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { RoutingNavHarness } from 'docs-app/tests/helpers/harnesses/examples/link-helper-nav'

module('Example | link-helper-nav', function (hooks) {
  // Active links depend on the router's URL, so this visits the page the example is on.
  setupApplicationTest(hooks)

  test('the link to this page is current, and a click is a transition', async function () {
    await visit('/primitives/link-helper.md')
    await waitUntil(() => new RoutingNavHarness().exists)
    const nav = new RoutingNavHarness()
    await nav.read('current').should.eql(['Link helper'])
    // external: a new tab
    await nav.attributeOf(nav.link('ember-primitives'), 'target').should.equal('_blank')
    await nav.attributeOf(nav.link('Proper links'), 'target').should.be.null()

    await nav.follow('Proper links')
    await the(currentURL()).should.equal('/primitives/proper-links.md')
    await a11yAudit()
  })
})

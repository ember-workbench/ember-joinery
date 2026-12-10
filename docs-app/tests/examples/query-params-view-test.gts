import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { currentURL, visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { ViewSwitcherHarness } from 'docs-app/tests/helpers/harnesses/examples/query-params-view'

module('Example | query-params-view', function (hooks) {
  // The view lives in the URL, so this visits the page the example is on, as an app's
  // acceptance test would visit the page with the switcher.
  setupApplicationTest(hooks)

  test('the URL picks the view, and the links change it', async function () {
    await visit('/primitives/query-params.md?view=grid')
    await waitUntil(() => new ViewSwitcherHarness().exists)
    const switcher = new ViewSwitcherHarness()
    await switcher.read('current').should.equal('grid')
    await switcher.read('status').should.equal('Showing the grid view.')

    await switcher.choose('list')
    await the(currentURL()).should.equal('/primitives/query-params.md?view=list')
    await switcher.read('current').should.equal('list')

    await switcher.choose('default')
    await the(currentURL()).should.equal('/primitives/query-params.md')
    await switcher.read('status').should.equal('Showing the default view.')
    await a11yAudit()
  })

  test('castToBoolean reads a flag', async function () {
    await visit('/primitives/query-params.md?view=list&compact=1')
    await waitUntil(() => new ViewSwitcherHarness().exists)
    await new ViewSwitcherHarness().read('status').should.equal('Showing the list view, compact.')

    await visit('/primitives/query-params.md?view=list&compact=false')
    await new ViewSwitcherHarness().read('status').should.equal('Showing the list view.')
    await a11yAudit()
  })
})

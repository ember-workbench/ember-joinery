import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { currentURL, visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { ExamplePage } from 'docs-app/tests/helpers/harnesses/examples/link-active'

module('Example | link-active', function (hooks) {
  // Active links depend on the router's URL, so this visits the page the example is on.
  setupApplicationTest(hooks)

  test('the link to this page is active, and red', async function () {
    await visit('/primitives/link.md')
    await waitUntil(() => new ExamplePage().hasLinks)
    const { 'This page': here, 'Related page': related } = new ExamplePage().links

    await here!.read('isCurrent').should.be.true()
    await here!.read('current').should.equal('page')
    await here!.attributeOf('element', 'data-active').should.equal('true')
    await here!.styleOf('element', 'color').should.equal('rgb(204, 0, 0)')
    await related!.read('isCurrent').should.be.false()

    await related!.follow()
    // a click is a transition
    await the(currentURL()).should.equal('/primitives/proper-links.md')
    await a11yAudit()
  })
})

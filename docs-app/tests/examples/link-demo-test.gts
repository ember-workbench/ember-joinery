import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { LinkHarness, the } from '@ember-joinery/test-support'
import { LinkDemo } from 'docs-app/tests/helpers/harnesses/examples/link-demo'

module('Example | link-demo', function (hooks) {
  // A Link reads the router, so this visits the page the example is on.
  setupApplicationTest(hooks)

  test('a link to another origin is external, and says so', async function () {
    await visit('/primitives/link.md')
    await waitUntil(() => new LinkDemo().hasLinks)
    const [home, mdn] = new LinkDemo().findAll(LinkHarness)

    await home!.read('text').should.equal('Home')
    await home!.read('opensInNewTab').should.be.false()
    // it yields isExternal
    await mdn!.read('text').should.equal('MDN ➚')
    await the(mdn!.opensInNewTab && mdn!.isIsolated).should.be.true()
    await a11yAudit()
  })
})

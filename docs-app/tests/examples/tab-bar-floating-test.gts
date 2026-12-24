import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabBarHarness, the } from '@ember-joinery/test-support'
import TabBarFloating from 'docs-app/examples/tab-bar-floating'

module('Example | tab-bar-floating', function (hooks) {
  setupRenderingTest(hooks)

  test('a capsule, with a search beside it and an accessory above', async function () {
    await render(<template><TabBarFloating /></template>)
    const bar = new TabBarHarness()
    await bar.read('variant').should.equal('floating')
    await bar.read('labels').should.eql(['Home', 'Inbox', 'Settings'])
    await bar.read('current').should.equal('Home')
    await bar.attributeOf('search', 'aria-label').should.equal('Search')
    await bar.attributeOf('search', 'href').should.equal('#search')
    await bar.textOf('accessory').should.include('Now playing')
    const surface = await bar.boxOf(bar.part('surface'))
    // the search is beside
    await the((await bar.boxOf('search')).left >= surface.right).should.be.true()
    // the accessory above
    await the((await bar.boxOf('accessory')).bottom <= surface.top).should.be.true()
    await a11yAudit()
  })
})

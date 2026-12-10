import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabsHarness, the } from '@ember-joinery/test-support'
import PageTabs from 'docs-app/examples/page-tabs'
import { ActivityPage } from 'docs-app/tests/helpers/harnesses/examples/page-tabs'

module('Example | page-tabs', function (hooks) {
  setupRenderingTest(hooks)

  test("a sticky header with tabs in its footer, which pick the body's content", async function () {
    await render(<template><PageTabs /></template>)
    const page = new ActivityPage()
    const tabs = new TabsHarness()
    await page.read('isHeaderSticky').should.be.true()
    await page.classesOf('header').should.include('jn-material')
    await page.tagNameOf('titleElement').should.equal('h2')
    // the tabs are the header's footer
    await the(page.headerFooter.contains(tabs.list)).should.be.true()
    await tabs.read('selected').should.equal('all')
    await page.read('items').should.have.length(16)
    await tabs.select('mentions')
    await page.textOf('body').should.include('No mentions yet.')
    await a11yAudit()
  })
})

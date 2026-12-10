import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, NavigationBarHarness } from '@ember-joinery/test-support'
import NavigationBarLargeTitle from 'docs-app/examples/navigation-bar-large-title'
import { Page } from 'docs-app/tests/helpers/harnesses/examples/navigation-bar-large-title'

module('Example | navigation-bar-large-title', function (hooks) {
  setupRenderingTest(hooks)

  test('a large title over a list, with one heading', async function () {
    await render(<template><NavigationBarLargeTitle /></template>)
    const bar = new NavigationBarHarness()

    await bar.read('hasLargeTitle').should.be.true()
    await bar.read('title').should.equal('Contacts')
    await bar.read('largeTitle').should.equal('Contacts')
    // the title in the bar is the heading
    await bar.tagNameOf('titleElement').should.equal('h1')
    // the copy is hidden
    await bar.attributeOf('largeTitleElement', 'aria-hidden').should.equal('true')
    await bar.find(ButtonHarness).read('label').should.equal('Add contact')
    await new Page().read('contacts').should.have.length(17)
    await a11yAudit()
  })
})

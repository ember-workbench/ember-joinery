import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import PageDemo from 'docs-app/examples/page-demo'
import { ContactsPage } from 'docs-app/tests/helpers/harnesses/examples/page-demo'

module('Example | page-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a header with a back button, a title, a description and an action', async function () {
    await render(<template><PageDemo /></template>)
    const page = new ContactsPage()
    await page.read('title').should.equal('Contacts')
    // Under the guide page's own h1, and the theme builder's h3 cards, the title is an h2.
    await page.tagNameOf('titleElement').should.equal('h2')
    await page.read('description').should.equal('Everyone you have talked to.')
    await page.back.read('label').should.equal('Back')
    // the back button is the nav
    await the(page.nav.contains(page.back.element)).should.be.true()
    await page.add.read('label').should.equal('Add contact')
    // the add button is an action
    await the(page.actions.contains(page.add.element)).should.be.true()
    await page.read('contacts').should.have.length(3)
    await a11yAudit()
  })
})

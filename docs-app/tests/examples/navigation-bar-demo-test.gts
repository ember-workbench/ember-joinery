import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, NavigationBarHarness, child, the } from '@ember-joinery/test-support'
import NavigationBarDemo from 'docs-app/examples/navigation-bar-demo'

/** The contact's bar: a page object, with its back and edit buttons. */
class ContactBar extends NavigationBarHarness {
  @child(ButtonHarness, { index: 0 }) declare back: ButtonHarness
  @child(ButtonHarness, { index: 1 }) declare edit: ButtonHarness
}

module('Example | navigation-bar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a bar with a back button, a title and an action', async function () {
    await render(<template><NavigationBarDemo /></template>)
    const bar = new ContactBar()

    await bar.read('title').should.equal('Ada Lovelace')
    await bar.tagNameOf('titleElement').should.equal('h1')
    await bar.read('hasLargeTitle').should.be.false()
    await bar.read('isSticky').should.be.true()
    const { back, edit } = bar
    await back.read('text').should.equal('Contacts')
    await the(bar.leading!.contains(back.element)).should.be.true()
    await edit.read('text').should.equal('Edit')
    await the(bar.trailing!.contains(edit.element)).should.be.true()
    await a11yAudit()
  })
})

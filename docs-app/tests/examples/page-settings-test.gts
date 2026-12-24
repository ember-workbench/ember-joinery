import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputHarness, PageHarness, child } from '@ember-joinery/test-support'
import PageSettings from 'docs-app/examples/page-settings'

/** The profile page: a page object, with its two inputs. */
class ProfilePage extends PageHarness {
  @child(InputHarness, { index: 0 }) declare name: InputHarness
  @child(InputHarness, { index: 1 }) declare email: InputHarness
}

module('Example | page-settings', function (hooks) {
  setupRenderingTest(hooks)

  test('a settings page keeps its form in a readable column', async function () {
    await render(<template><PageSettings /></template>)
    const page = new ProfilePage()
    await page.read('variant').should.equal('settings')
    await page.read('title').should.equal('Profile')
    await page.styleOf('body', 'max-width').should.equal('816px')
    await page.name.read('label').should.equal('Name')
    await page.name.read('value').should.equal('Ada Lovelace')
    await page.email.read('label').should.equal('Email')
    await page.email.read('type').should.equal('email')
    await a11yAudit()
  })
})

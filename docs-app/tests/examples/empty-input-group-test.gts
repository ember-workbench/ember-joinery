import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputGroupHarness, KbdHarness } from '@ember-joinery/test-support'
import EmptyInputGroup from 'docs-app/examples/empty-input-group'
import { NotFound } from 'docs-app/tests/helpers/harnesses/examples/empty-input-group'

module('Example | empty-input-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a 404 page with a search field in its content', async function () {
    await render(<template><EmptyInputGroup /></template>)
    const empty = new NotFound()
    await empty.read('title').should.equal('404 - Not Found')
    const search = empty.find(InputGroupHarness)
    await search.read('placeholder').should.equal('Try searching for pages...')
    await search.find(KbdHarness).read('label').should.equal('/')
    await empty.textOf('supportLink').should.equal('Contact support')
    await search.fillIn('pricing')
    await search.read('value').should.equal('pricing')
    await a11yAudit()
  })
})

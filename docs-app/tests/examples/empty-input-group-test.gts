import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputGroupHarness, KbdHarness } from '@ember-joinery/test-support'
import EmptyInputGroup from 'docs-app/examples/empty-input-group'
import { NotFound } from 'docs-app/tests/helpers/harnesses/examples/empty-input-group'

/** The audit, but for Kbd's keys, whose upstream colours fall short of AA (see the Kbd page). */
const BUT_THE_KEYS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="kbd"]']],
}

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
    await a11yAudit(BUT_THE_KEYS)
  })
})

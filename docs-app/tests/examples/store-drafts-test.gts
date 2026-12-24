import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import StoreDrafts from 'docs-app/examples/store-drafts'
import { ReplyHarness } from 'docs-app/tests/helpers/harnesses/examples/store-drafts'

module('Example | store-drafts', function (hooks) {
  setupRenderingTest(hooks)

  test('each reply keeps its own draft', async function () {
    await render(<template><StoreDrafts /></template>)
    const ada = new ReplyHarness('Ada')
    const grace = new ReplyHarness('Grace')

    await ada.write('Thanks!')
    await ada.read('count').should.equal('7 characters')
    // Grace's draft is another instance
    await grace.read('count').should.equal('0 characters')

    await grace.write('See you then.')
    await grace.read('count').should.equal('13 characters')
    await ada.read('count').should.equal('7 characters')
    await a11yAudit()
  })
})

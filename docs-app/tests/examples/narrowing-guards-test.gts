import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import NarrowingGuards from 'docs-app/examples/narrowing-guards'
import { GuardsHarness } from 'docs-app/tests/helpers/harnesses/examples/narrowing-guards'

module('Example | narrowing-guards', function (hooks) {
  setupRenderingTest(hooks)

  test('each guard answers for each value', async function () {
    await render(<template><NarrowingGuards /></template>)
    const table = new GuardsHarness()
    await table.read('answers', "'hello'").should.eql(['yes', 'no', 'no'])
    await table.read('answers', '42').should.eql(['no', 'no', 'no'])
    await table.read('answers', 'a <p> element').should.eql(['no', 'yes', 'no'])
    await table.read('answers', 'class Card').should.eql(['no', 'no', 'yes'])
    await table.read('answers', '() => new Card()').should.eql(['no', 'no', 'no'])
    await a11yAudit()
  })
})

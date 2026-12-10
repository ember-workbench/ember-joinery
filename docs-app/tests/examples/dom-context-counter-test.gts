import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import DomContextCounter from 'docs-app/examples/dom-context-counter'
import { CounterHarness } from 'docs-app/tests/helpers/harnesses/examples/dom-context-counter'

module('Example | dom-context-counter', function (hooks) {
  setupRenderingTest(hooks)

  test('every consumer reads the one counter the provider made', async function () {
    await render(<template><DomContextCounter /></template>)
    const counter = new CounterHarness()
    await counter.read('count').should.equal(0)

    await counter.increment()
    await counter.increment()
    await counter.decrement()
    await counter.read('count').should.equal(1)
    // the other consumer agrees
    await counter.read('echo').should.equal('The count is 1.')
    await a11yAudit()
  })
})

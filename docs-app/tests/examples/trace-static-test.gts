import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TraceHarness, TraceLineHarness } from '@ember-joinery/test-support'
import TraceStatic from 'docs-app/examples/trace-static'

module('Example | trace-static', function (hooks) {
  setupRenderingTest(hooks)

  test('one line on its own, read as text', async function () {
    await render(<template><TraceStatic /></template>)
    const trace = new TraceHarness()
    await trace.read('titles').should.eql(['Created branch fix/frozen-lockfile'])
    const line = new TraceLineHarness()
    // nothing wraps it, so it is not a tab stop
    await line.read('control').should.be.null()
    await line.read('icons').should.have.length(1)
    await line.read('status').should.be.null()
    await a11yAudit()
  })
})

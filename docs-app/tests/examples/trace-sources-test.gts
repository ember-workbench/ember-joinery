import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TraceCollapsibleHarness, TraceHarness, the } from '@ember-joinery/test-support'
import TraceSources from 'docs-app/examples/trace-sources'

module('Example | trace-sources', function (hooks) {
  setupRenderingTest(hooks)

  test('an open row whose detail is a trace of links', async function () {
    await render(<template><TraceSources /></template>)
    const row = new TraceCollapsibleHarness()
    await row.read('isOpen').should.be.true()
    await row.line.read('title').should.equal('Used 3 sources')
    const sources = row.find(TraceHarness)
    await sources.read('lines').should.have.length(3)
    await the(sources.lines.every(line => line.opensInNewTab)).should.be.true()
    await sources.lines[2]!.read('href').should.equal('https://pnpm.io/settings#minimumreleaseage')
    await a11yAudit()
  })
})

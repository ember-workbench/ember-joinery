import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  BadgeHarness,
  TraceCollapsibleHarness,
  TraceHarness,
  the,
} from '@ember-joinery/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import TraceSteps from 'docs-app/examples/trace-steps'

/** A trace collapsible, with the first element in its content. */
class TraceStep extends TraceCollapsibleHarness {
  get firstContentChild(): Element | null {
    return this.content.firstElementChild
  }
}

module('Example | trace-steps', function (hooks) {
  setupRenderingTest(hooks)

  test('a running summary that opens onto its steps', async function () {
    await render(<template><TraceSteps /></template>)
    const [summary, search, cacheKey] = TraceStep.findAll()
    await summary!.read('isOpen').should.be.true()
    await summary!.line.read('isRunning').should.be.true()
    // the summary has no icon of its own
    await summary!.line.read('icons').should.have.length(0)
    const steps = summary!.find(TraceHarness)
    await steps
      .read('titles')
      .should.eql([
        'Searched for the checkout build log',
        'Read the last twelve deploys',
        'Searching for the cache key',
      ])
    await steps.lines[1]!.read('isLink').should.be.true()
    await search!.open()
    await the(search!.findAll(BadgeHarness).map(badge => badge.text)).should.eql([
      'vercel.com',
      'github.com',
    ])
    await search!.styleOf('firstContentChild', 'display').should.equal('flex')
    await cacheKey!.line.read('isRunning').should.be.true()
    await cacheKey!.open()
    await cacheKey!.find(CodeBlockHarness).read('code').should.equal('cache key image optimization')
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TraceHarness, tab } from '@ember-joinery/test-support'
import TraceLink from 'docs-app/examples/trace-link'

module('Example | trace-link', function (hooks) {
  setupRenderingTest(hooks)

  test('two link rows, one to a new tab that says so', async function () {
    await render(<template><TraceLink /></template>)
    const [docs, astro] = new TraceHarness().lines
    await docs!.read('isLink').should.be.true()
    await docs!.read('href').should.equal('#link')
    await docs!.read('opensInNewTab').should.be.false()
    await astro!.read('opensInNewTab').should.be.true()
    await astro!.read('title').should.equal('Install Astro | docs.astro.build (opens in a new tab)')
    // an arrow after the title
    await astro!.read('icons').should.have.length(2)
    await tab()
    // the link is the tab stop
    await docs!.isFocusedAt('control').should.be.true()
    await a11yAudit()
  })
})

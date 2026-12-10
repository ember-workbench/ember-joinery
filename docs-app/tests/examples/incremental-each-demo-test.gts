import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import IncrementalEachDemo from 'docs-app/examples/incremental-each-demo'
import { DemoHarness } from 'docs-app/tests/helpers/harnesses/examples/incremental-each-demo'

module('Example | incremental-each-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('every one of the 20,000 rows ends up in the document', async function () {
    // The list's test waiter holds `render` until the last batch is in.
    await render(<template><IncrementalEachDemo /></template>)
    const demo = new DemoHarness()
    await demo.read('rowCount').should.equal(20_000)
    // demo.status
    await the(demo.status.includes('20000 rows · 50 batches')).should.be.true()
    // and it’s done
    await the(demo.status.endsWith('(done)')).should.be.true()

    await demo.toggle()
    // hidden
    await demo.read('rowCount').should.equal(0)
    await demo.toggle()
    // shown again, in full
    await demo.read('rowCount').should.equal(20_000)

    await demo.read('mode').should.equal('lazy')
    await demo.switchMode()
    // the mode switched
    await demo.read('mode').should.equal('sync')
    await demo.read('rowCount').should.equal(20_000)
    await a11yAudit()
  })
})

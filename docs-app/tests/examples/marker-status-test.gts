import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MarkerHarness, SpinnerHarness } from '@ember-joinery/test-support'
import MarkerStatus from 'docs-app/examples/marker-status'

module('Example | marker-status', function (hooks) {
  setupRenderingTest(hooks)

  test('two status markers, each with a spinner, one as a separator', async function () {
    await render(<template><MarkerStatus /></template>)
    const [compacting, running] = MarkerHarness.findAll()
    for (const marker of [compacting!, running!]) {
      // `${marker.text}: role="status"`
      await marker.read('isStatus').should.be.true()
      // a spinner in its icon
      await marker.find(SpinnerHarness).read('exists').should.be.true()
    }
    await compacting!.read('text').should.equal('Compacting conversation')
    await running!.read('text').should.equal('Running tests')
    await running!.read('variant').should.equal('separator')
    await a11yAudit()
  })
})

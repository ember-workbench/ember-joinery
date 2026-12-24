import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MarkerHarness, the } from '@ember-joinery/test-support'
import MarkerBorder from 'docs-app/examples/marker-border'

module('Example | marker-border', function (hooks) {
  setupRenderingTest(hooks)

  test('status rows, each with an icon and a line under it', async function () {
    await render(<template><MarkerBorder /></template>)
    const rows = MarkerHarness.findAll()
    await the(rows.map(marker => marker.text)).should.eql([
      'Switched to release-candidate',
      'Reviewed 8 related files',
      'Opened implementation notes',
    ])
    for (const marker of rows) {
      await marker.read('variant').should.equal('border')
      await marker.read('hasIcon').should.be.true()
      // border-b
      await marker.styleOf('element', 'border-bottom-width').should.equal('1px')
      // pb-2
      await marker.styleOf('element', 'padding-bottom').should.equal('8px')
    }
    await a11yAudit()
  })
})

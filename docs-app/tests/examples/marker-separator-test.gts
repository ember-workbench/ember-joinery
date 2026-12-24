import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MarkerHarness, the } from '@ember-joinery/test-support'
import MarkerSeparator from 'docs-app/examples/marker-separator'

module('Example | marker-separator', function (hooks) {
  setupRenderingTest(hooks)

  test('labelled dividers, read as their text', async function () {
    await render(<template><MarkerSeparator /></template>)
    const separators = MarkerHarness.findAll()
    await the(separators.map(marker => marker.text)).should.eql([
      'Today',
      'Worked for 42s',
      'Conversation compacted',
    ])
    for (const marker of separators) {
      await marker.read('variant').should.equal('separator')
      // no separator role, so the label is announced
      await marker.read('role').should.be.null()
      const box = await marker.boxOf()
      const label = await marker.boxOf('content')
      // `${marker.text}: centred between its lines`
      await the(Math.abs(label.left - box.left - (box.right - label.right)) <= 1).should.be.true()
    }
    await a11yAudit()
  })
})

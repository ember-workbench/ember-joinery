import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import MarkerIcon from 'docs-app/examples/marker-icon'
import { IconMarker } from 'docs-app/tests/helpers/harnesses/examples/marker-icon'

module('Example | marker-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('an icon beside the text, in a separator, and stacked above it with flex-col', async function () {
    await render(<template><MarkerIcon /></template>)
    const [inline, separator, stacked] = IconMarker.findAll()
    for (const marker of [inline!, separator!, stacked!]) {
      await marker.read('hasIcon').should.be.true()
      await marker.attributeOf('icon', 'aria-hidden').should.equal('true')
      await marker.styleOf('svg', 'width').should.equal('16px')
    }
    await separator!.read('variant').should.equal('separator')

    await stacked!.styleOf('element', 'flex-direction').should.equal('column')
    // the icon above the text
    await the(
      (await stacked!.boxOf('icon')).bottom <= (await stacked!.boxOf('content')).top,
    ).should.be.true()
    await stacked!.read('text').should.equal('Syncing completed')
    await a11yAudit()
  })
})

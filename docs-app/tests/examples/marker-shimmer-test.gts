import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MarkerHarness } from '@ember-joinery/test-support'
import MarkerShimmer from 'docs-app/examples/marker-shimmer'

module('Example | marker-shimmer', function (hooks) {
  setupRenderingTest(hooks)

  test("streaming status text, with shadcn's shimmer utility on the content", async function () {
    await render(<template><MarkerShimmer /></template>)
    const [thinking, reading] = MarkerHarness.findAll()
    await thinking!.read('text').should.equal('Thinking...')
    await reading!.read('text').should.equal('Reading 4 files')
    await reading!.read('variant').should.equal('separator')
    for (const marker of [thinking!, reading!]) {
      await marker.read('isStatus').should.be.true()
      // the shimmer animates
      await marker.styleOf('content', 'animation-name').should.not.equal('none')
      // a gradient, clipped to the text
      await marker.styleOf('content', 'background-image').should.not.equal('none')
    }
    await a11yAudit()
  })
})

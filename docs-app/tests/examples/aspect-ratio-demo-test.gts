import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import AspectRatioDemo from 'docs-app/examples/aspect-ratio-demo'
import { PhotoHarness } from 'docs-app/tests/helpers/harnesses/examples/aspect-ratio-demo'

module('Example | aspect-ratio-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a photo at 16:9, as wide as its max-w-sm column', async function () {
    await render(<template><AspectRatioDemo /></template>)
    const photo = new PhotoHarness()
    // max-w-sm
    await photo.read('width').should.equal(384)
    // 384 × 9 / 16
    await photo.read('height').should.equal(216)
    await photo.attributeOf('image', 'alt').should.equal('A gray gradient')
    // the image fills it
    await photo.styleOf('image', 'width').should.equal('384px')
    await photo.styleOf('image', 'height').should.equal('216px')
    // rounded-lg
    await photo.styleOf('element', 'border-top-left-radius').should.equal('10px')
    await a11yAudit()
  })
})

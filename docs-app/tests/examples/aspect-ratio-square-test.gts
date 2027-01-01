import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import AspectRatioSquare from 'docs-app/examples/aspect-ratio-square'
import { PhotoFrame } from 'docs-app/tests/helpers/harnesses/examples/aspect-ratio-square'

module('Example | aspect-ratio-square', function (hooks) {
  setupRenderingTest(hooks)

  test('a square photo, 12rem across', async function () {
    await render(<template><AspectRatioSquare /></template>)
    const photo = new PhotoFrame()
    await the([photo.width, photo.height]).should.eql([192, 192])
    await photo.read('ratio').should.equal(1)
    await photo.attributeOf('image', 'alt').should.equal('A gray gradient')
    await a11yAudit()
  })
})

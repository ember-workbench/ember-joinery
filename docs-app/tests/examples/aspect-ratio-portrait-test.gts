import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AspectRatioHarness, the } from '@ember-joinery/test-support'
import AspectRatioPortrait from 'docs-app/examples/aspect-ratio-portrait'

module('Example | aspect-ratio-portrait', function (hooks) {
  setupRenderingTest(hooks)

  test('a portrait photo at 9:16, 10rem across', async function () {
    await render(<template><AspectRatioPortrait /></template>)
    const photo = new AspectRatioHarness()
    await photo.read('width').should.equal(160)
    // 160 × 16 / 9
    await the(Math.round(photo.height * 100) / 100).should.equal(284.44)
    // taller than it is wide
    await the(photo.ratio < 1).should.be.true()
    await a11yAudit()
  })
})

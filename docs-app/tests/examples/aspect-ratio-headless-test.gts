import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AspectRatioHarness } from '@ember-joinery/test-support'
import AspectRatioHeadless from 'docs-app/examples/aspect-ratio-headless'

module('Example | aspect-ratio-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a box held to 16:9 at the width of its container', async function () {
    await render(<template><AspectRatioHeadless /></template>)
    const box = new AspectRatioHarness()
    // w-64
    await box.read('width').should.equal(256)
    // 256 × 9 / 16
    await box.read('height').should.equal(144)
    await box.textOf().should.equal('16 : 9')
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the } from '@ember-joinery/test-support'
import AspectRatioRtl from 'docs-app/examples/aspect-ratio-rtl'
import { FigurePhoto } from 'docs-app/tests/helpers/harnesses/examples/aspect-ratio-rtl'

module('Example | aspect-ratio-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, a 16:9 figure with its caption', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><AspectRatioRtl /></DirectionProvider>
      </template>,
    )
    const photo = new FigurePhoto()
    // max-w-sm at 16:9
    await the([photo.width, photo.height]).should.eql([384, 216])
    await photo.textOf('caption').should.equal('منظر طبيعي جميل')
    // m-0, as preflight's
    await photo.styleOf('figure', 'margin-left').should.equal('0px')
    await photo.styleOf('caption', 'direction').should.equal('rtl')
    await a11yAudit()
  })
})

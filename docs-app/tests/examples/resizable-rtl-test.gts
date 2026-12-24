import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ResizableHarness, the } from '@ember-joinery/test-support'
import ResizableRtl from 'docs-app/examples/resizable-rtl'

module('Example | resizable-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the first panel is on the right, and Left grows it', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><ResizableRtl /></DirectionProvider>
      </template>,
    )
    const [outer, inner] = ResizableHarness.findAll()
    const [first, second] = outer!.panels
    await outer!.textOf(first!).should.include('واحد')
    const firstBox = await outer!.boxOf(first!)
    const secondBox = await outer!.boxOf(second!)
    // the first panel is on the right
    await the(firstBox.left > secondBox.left).should.be.true()
    await inner!.read('sizes').should.eql([25, 75])

    await outer!.press(0, 'ArrowLeft')
    // Left moves the handle left: the first panel grows
    await outer!.read('sizes').should.eql([55, 45])
    await outer!.drag(0, 38)
    // a drag right shrinks it
    await the(outer!.sizes.map(Math.round)).should.eql([45, 55])
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import { CarouselHarness } from '@ember-joinery/carousel/test-support'
import CarouselRtl from 'docs-app/examples/carousel-rtl'

module('Example | carousel-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left: Arabic numerals, the slides run from the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><CarouselRtl /></DirectionProvider>
      </template>,
    )
    const carousel = new CarouselHarness()

    await carousel.read('direction').should.equal('rtl')
    await carousel.read('label').should.equal('أرقام')
    await carousel.read('slideTexts').should.eql(['١', '٢', '٣', '٤', '٥'])
    // named in Arabic
    await the(carousel.slideLabels[1]).should.equal('٢ من ٥')
    const [first, second] = carousel.slides
    // the second card waits on the left
    const secondBox = await carousel.boxOf(second!)
    const firstBox = await carousel.boxOf(first!)
    await the(secondBox.left < firstBox.left).should.be.true()

    const [previous, next] = carousel.findAll(ButtonHarness)
    await previous!.read('label').should.equal('الشريحة السابقة')
    await next!.read('label').should.equal('الشريحة التالية')
    const content = await carousel.boxOf('content')
    // previous on the right
    await the((await previous!.boxOf()).left >= content.right).should.be.true()
    // next on the left
    await the((await next!.boxOf()).right <= content.left).should.be.true()

    await carousel.scrollNext()
    await carousel.read('slidesInView').should.eql([1])
    await carousel.press('ArrowLeft')
    // the left arrow goes on
    await carousel.read('slidesInView').should.eql([2])
    await carousel.swipe('previous')
    // a swipe to the left goes back
    await carousel.read('slidesInView').should.eql([1])
    await a11yAudit()
  })
})

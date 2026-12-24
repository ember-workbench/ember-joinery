import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CarouselHarness } from '@ember-joinery/carousel/test-support'
import CarouselSize from 'docs-app/examples/carousel-size'

module('Example | carousel-size', function (hooks) {
  setupRenderingTest(hooks)

  test('a third of the carousel each on a wide screen, aligned to the start', async function () {
    await render(<template><CarouselSize /></template>)
    const carousel = new CarouselHarness()

    // The test runs in a 1440px window, so the lg: and md: classes apply.
    // md:max-w-sm
    await carousel.styleOf('element', 'width').should.equal('384px')
    const [first] = carousel.slides
    // lg:basis-1/3
    await carousel.styleOf(first!, 'flex-basis').should.equal('33.3333%')
    // three at once, from the start
    await carousel.read('slidesInView').should.eql([0, 1, 2])

    await carousel.scrollNext()
    await carousel.read('slidesInView').should.eql([1, 2, 3])
    await carousel.scrollNext()
    await carousel.read('slidesInView').should.eql([2, 3, 4])
    // it stops where the last card shows
    await carousel.read('canScrollNext').should.be.false()
    await a11yAudit()
  })
})

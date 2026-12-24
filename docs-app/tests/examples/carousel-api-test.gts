import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import CarouselApiDemo from 'docs-app/examples/carousel-api'
import { CountedCarousel } from 'docs-app/tests/helpers/harnesses/examples/carousel-api'

module('Example | carousel-api', function (hooks) {
  setupRenderingTest(hooks)

  test('the API counts the slides, and its select event follows the current one', async function () {
    await render(<template><CarouselApiDemo /></template>)
    const carousel = new CountedCarousel()

    // from scrollSnapList() and selectedScrollSnap()
    await carousel.textOf('count').should.equal('Slide 1 of 5')
    await carousel.scrollNext()
    // on select
    await carousel.textOf('count').should.equal('Slide 2 of 5')
    await carousel.scrollNext()
    await carousel.textOf('count').should.equal('Slide 3 of 5')
    await carousel.scrollPrev()
    await carousel.textOf('count').should.equal('Slide 2 of 5')
    await carousel.read('slidesInView').should.eql([1])
    await a11yAudit()
  })
})

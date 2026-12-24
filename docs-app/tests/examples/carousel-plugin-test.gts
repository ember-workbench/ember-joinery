import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CarouselHarness } from '@ember-joinery/carousel/test-support'
import CarouselPlugin from 'docs-app/examples/carousel-plugin'

const wait = (ms: number) => new Promise(resolve => setTimeout(resolve, ms))

module('Example | carousel-plugin', function (hooks) {
  setupRenderingTest(hooks)

  test('autoplay moves on every two seconds, until the pointer is over it', async function () {
    await render(<template><CarouselPlugin /></template>)
    const carousel = new CarouselHarness()
    await carousel.read('slidesInView').should.eql([0])

    await carousel.waitForSlide(1, { timeout: 4000 })
    // on to the next, by itself
    await carousel.read('slidesInView').should.eql([1])

    await carousel.locate().hover()
    await wait(2500)
    await settled()
    // hovering stops it
    await carousel.read('slidesInView').should.eql([1])
    await a11yAudit()
  })
})

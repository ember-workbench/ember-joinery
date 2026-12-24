import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, CardHarness, the } from '@ember-joinery/test-support'
import { CarouselHarness } from '@ember-joinery/carousel/test-support'
import CarouselDemo from 'docs-app/examples/carousel-demo'

module('Example | carousel-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('five numbered cards, one at a time, with a button either side', async function () {
    await render(<template><CarouselDemo /></template>)
    const carousel = new CarouselHarness()

    await carousel.read('label').should.equal('Numbers')
    await carousel.read('roleDescription').should.equal('carousel')
    await carousel.read('slideTexts').should.eql(['1', '2', '3', '4', '5'])
    await carousel
      .read('slideLabels')
      .should.eql(['1 of 5', '2 of 5', '3 of 5', '4 of 5', '5 of 5'])
    // sm:max-w-xs
    await the(carousel.element.offsetWidth).should.equal(320)
    // a card in each slide
    await carousel.read('findAll', CardHarness).should.have.length(5)
    const card = carousel.find(CardHarness).content
    // aspect-square
    await the(card.offsetWidth).should.equal(card.offsetHeight)

    await carousel.read('slidesInView').should.eql([0])
    // it starts at the first
    await carousel.read('canScrollPrev').should.be.false()
    const [previous, next] = carousel.findAll(ButtonHarness)
    await previous!.read('label').should.equal('Previous slide')
    await next!.read('label').should.equal('Next slide')

    await carousel.scrollNext()
    // the next card
    await carousel.read('slidesInView').should.eql([1])
    await carousel.press('ArrowRight')
    // and with the arrow keys
    await carousel.read('slidesInView').should.eql([2])
    await carousel.swipe('previous')
    // or a swipe
    await carousel.read('slidesInView').should.eql([1])
    await a11yAudit()
  })
})

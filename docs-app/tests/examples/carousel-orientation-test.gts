import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CarouselHarness } from '@ember-joinery/carousel/test-support'
import CarouselOrientation from 'docs-app/examples/carousel-orientation'

module('Example | carousel-orientation', function (hooks) {
  setupRenderingTest(hooks)

  test('vertical: two cards at a time, with the buttons above and below', async function () {
    await render(<template><CarouselOrientation /></template>)
    const carousel = new CarouselHarness()

    await carousel.read('orientation').should.equal('vertical')
    // h-[270px]
    await the(carousel.container.offsetHeight).should.equal(270)
    // -mt-1
    await carousel.styleOf('container', 'margin-top').should.equal('-4px')
    // basis-1/2
    await carousel.read('slidesInView').should.eql([0, 1])

    const content = await carousel.boxOf('content')
    // previous above
    await the((await carousel.boxOf('previous')).bottom <= content.top).should.be.true()
    // next below
    await the((await carousel.boxOf('next')).top >= content.bottom).should.be.true()
    // its arrow points up
    await carousel.styleOf('previous', 'rotate').should.equal('90deg')

    await carousel.scrollNext()
    await carousel.read('slidesInView').should.eql([1, 2])
    await carousel.press('ArrowDown')
    // the down arrow goes on
    await carousel.read('slidesInView').should.eql([2, 3])
    await carousel.swipe('previous')
    // a swipe down goes back
    await carousel.read('slidesInView').should.eql([1, 2])
    await a11yAudit()
  })
})

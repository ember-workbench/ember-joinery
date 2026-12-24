import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import RatingHeadlessNoStyles from 'docs-app/examples/rating-headless-no-styles'
import { StarRating } from 'docs-app/tests/helpers/harnesses/examples/rating-headless-no-styles'

module('Example | rating-headless-no-styles', function (hooks) {
  setupRenderingTest(hooks)

  test('the block shows the rating, and rating.Stars draws a star component for each item', async function () {
    await render(<template><RatingHeadlessNoStyles /></template>)
    const rating = new StarRating()

    await rating.read('label').should.equal('Rate it')
    await rating.textOf().should.include('0 of 5')
    await rating.read('starTexts').should.equal('★ ★ ★ ★ ★')
    // Star, once an item
    await rating.read('icons').should.have.length(5)
    await rating.classesOf(rating.part('items')).should.include('flex')

    await rating.select(4)
    await rating.read('value').should.equal(4)
    await rating.read('stars').should.equal('★ ★ ★ ★ ☆')
    await rating.textOf().should.include('4 of 5')

    await rating.focus()
    await rating.read('focused').should.equal(4)
    await rating.press('ArrowLeft')
    await rating.read('value').should.equal(3)
    await rating.textOf().should.include('3 of 5')
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { RatingFieldHarness } from '@ember-joinery/formwright/test-support'
import FormwrightRating from 'docs-app/examples/formwright-rating'
import { HintedRatingField } from 'docs-app/tests/helpers/harnesses/examples/formwright-rating'

class ReviewForm extends FormHarness {
  static override formName = 'review'
  @field(HintedRatingField) declare rating: HintedRatingField
  @field(RatingFieldHarness) declare value: RatingFieldHarness
}

module('Example | formwright-rating', function (hooks) {
  setupRenderingTest(hooks)

  test('a rating stores the stars picked, its hint and errors on each one', async function () {
    await render(<template><FormwrightRating /></template>)
    const review = new ReviewForm()
    await the(review.rating.label).should.equal('Rating')
    // which names the stars
    await review.rating.rating.read('label').should.equal('Rating')
    await the(review.rating.value).should.be.null()
    const stars = review.rating.rating
    await stars.attributeOf(stars.input(1), 'aria-describedby').should.equal(review.rating.hintId)

    await review.submit()
    await the(review.rating.errors).should.eql(['Pick a rating.'])
    await stars.attributeOf(stars.input(1), 'aria-invalid').should.equal('true')
    await stars.isFocusedAt(stars.input(1)).should.be.true()
    await a11yAudit()

    await review.rating.select(4)
    await the(review.rating.value).should.equal(4)
    await the(review.rating.stars).should.equal('★ ★ ★ ★ ☆')
    // the error clears once it is picked
    await the(review.rating.errors).should.eql([])

    // half stars, with @step
    await the(review.value.value).should.equal(3.5)
    await review.value.rating.read('labelOf', 3.5).should.equal('3.5 stars')
    await review.value.focus()
    await review.value.press('ArrowRight')
    await the(review.value.value).should.equal(4)
    await a11yAudit()
  })
})

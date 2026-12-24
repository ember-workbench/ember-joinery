import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { RatingHarness, tab } from '@ember-joinery/test-support'
import RatingDemo from 'docs-app/examples/rating-demo'

/** The rating, with the caption around it that says the value. */
class RecipeRating extends RatingHarness {
  get caption(): HTMLElement {
    return this.element.parentElement!
  }
}

module('Example | rating-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a half rating, three and a half stars to start; a click or the arrows rate', async function () {
    await render(<template><RatingDemo /></template>)
    const recipe = new RecipeRating()

    await recipe.read('label').should.equal('Rate this recipe')
    // an item for each half star
    await recipe.read('total').should.equal(10)
    await recipe.read('value').should.equal(3.5)
    await recipe.read('labelOf', 4.5).should.equal('4.5 stars')
    await recipe.textOf('caption').should.include('3.5 out of 5')

    await recipe.select(2)
    await recipe.read('value').should.equal(2)
    await recipe.textOf('caption').should.include('2 out of 5')

    await recipe.focus()
    // focus on the picked half star
    await recipe.read('focused').should.equal(2)
    await recipe.press('ArrowRight')
    // by half a star
    await recipe.read('value').should.equal(2.5)
    await recipe.select(2.5)
    // picking it again clears it
    await recipe.read('value').should.equal(0)
    await a11yAudit()
  })

  test('Tab reaches the picked half star', async function () {
    await render(<template><RatingDemo /></template>)
    const recipe = new RatingHarness()
    await tab()
    await recipe.read('focused').should.equal(3.5)
    await a11yAudit()
  })
})

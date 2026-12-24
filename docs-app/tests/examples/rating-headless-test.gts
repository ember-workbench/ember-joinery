import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { RatingHarness } from '@ember-joinery/test-support'
import RatingHeadless from 'docs-app/examples/rating-headless'

module('Example | rating-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a range input rates in quarters', async function () {
    await render(<template><RatingHeadless /></template>)
    const film = new RatingHarness()

    await film.read('label').should.equal('Rate the film')
    await film.read('value').should.equal(2.75)
    await film.textOf().should.include('2.75 / 5')
    await film.select(4.25)
    await film.read('value').should.equal(4.25)
    await film.textOf().should.include('4.25 / 5')
    await film.attributeOf(film.part('range'), 'step').should.equal('0.25')
    await a11yAudit()
  })
})

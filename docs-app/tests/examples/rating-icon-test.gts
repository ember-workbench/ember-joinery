import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { IconHarness, RatingHarness, the } from '@ember-joinery/test-support'
import RatingIcon from 'docs-app/examples/rating-icon'

module('Example | rating-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('three hearts, two of them filled, each named a heart', async function () {
    await render(<template><RatingIcon /></template>)
    const rating = new RatingHarness()

    await rating.read('label').should.equal('How much do you like it?')
    await rating.read('total').should.equal(3)
    await rating.read('stars').should.equal('★ ★ ☆')
    await the(rating.options.map(value => rating.labelOf(value))).should.eql([
      '1 heart',
      '2 hearts',
      '3 hearts',
    ])
    await rating.read('findAll', IconHarness).should.have.length(3)
    await rating.select(3)
    await rating.read('stars').should.equal('★ ★ ★')
    await a11yAudit()
  })
})

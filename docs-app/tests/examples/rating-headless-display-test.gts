import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { RatingHarness } from '@ember-joinery/test-support'
import RatingHeadlessDisplay from 'docs-app/examples/rating-headless-display'

module('Example | rating-headless-display', function (hooks) {
  setupRenderingTest(hooks)

  test('three ratings to show: summarised, in a label block, and in a block of their own', async function () {
    await render(<template><RatingHeadlessDisplay /></template>)
    const [summarised, labelled, laidOut] = RatingHarness.findAll()

    await summarised!.read('summary').should.equal('Rated 2 out of 5')
    await summarised!.read('stars').should.equal('★ ★ ☆ ☆ ☆')
    await summarised!.read('isReadonly').should.be.true()

    await labelled!.textOf(labelled!.part('label')).should.equal('4 of 5')
    // the label block shows the rating instead
    await labelled!.read('summary').should.equal('')
    await labelled!.read('stars').should.equal('★ ★ ★ ★ ☆')

    await laidOut!.read('value').should.equal(3)
    // rating.Stars draws every item
    await laidOut!.read('stars').should.equal('★ ★ ★ ☆ ☆')
    // with the default icon
    await laidOut!.read('starTexts').should.equal('★ ★ ★ ★ ★')
    await laidOut!.textOf().should.include('3 of 5')
    await laidOut!.read('isReadonly').should.be.true()

    await laidOut!.select(5)
    // display only: a click changes nothing
    await laidOut!.read('value').should.equal(3)
    await a11yAudit()
  })
})

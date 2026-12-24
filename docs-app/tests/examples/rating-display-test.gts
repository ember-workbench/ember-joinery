import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { RatingHarness } from '@ember-joinery/test-support'
import RatingDisplay from 'docs-app/examples/rating-display'

module('Example | rating-display', function (hooks) {
  setupRenderingTest(hooks)

  test('ratings to show, which say what they are and keep their value', async function () {
    await render(<template><RatingDisplay /></template>)
    const [summarised, labelled, readonly] = RatingHarness.findAll()

    await summarised!.read('summary').should.equal('Rated 4 out of 5')
    await summarised!.read('stars').should.equal('★ ★ ★ ★ ☆')
    await summarised!.read('isReadonly').should.be.true()
    await summarised!.attributeOf('element', 'data-size').should.equal('sm')

    await labelled!.textOf(labelled!.part('label')).should.equal('3 of 5')
    await labelled!.read('summary').should.equal('')

    await readonly!.read('label').should.equal('Your rating')
    await readonly!.select(5)
    // a readonly rating keeps its value
    await readonly!.read('value').should.equal(2)
    await a11yAudit()
  })
})

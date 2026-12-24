import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { QuestionnaireHarness, setupToaster } from '@ember-joinery/test-support'
import QuestionnaireNavigationState from 'docs-app/examples/questionnaire-navigation-state'

module('Example | questionnaire-navigation-state', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('Next is disabled, and dimmed, until the item is answered', async function () {
    await render(
      <template>
        <QuestionnaireNavigationState />
        <Toaster />
      </template>,
    )
    const q = new QuestionnaireHarness()
    const next = q.button('next')
    await q.attributeOf(next, 'disabled').should.not.be.null()
    await q.attributeOf(next, 'data-status').should.equal('unanswered')
    await q.attributeOf(next, 'data-variant').should.equal('secondary')
    // data-[status=unanswered]:opacity-50
    await q.styleOf(next, 'opacity').should.equal('0.5')
    await q.choose('tests')
    await q.attributeOf(next, 'disabled').should.be.null()
    await q.attributeOf(next, 'data-status').should.equal('answered')
    await q.next()
    // the next item starts unanswered
    await q.attributeOf(q.button('submit'), 'disabled').should.not.be.null()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { QuestionnaireHarness, ToasterHarness, setupToaster } from '@ember-joinery/test-support'
import QuestionnaireSkip from 'docs-app/examples/questionnaire-skip'

module('Example | questionnaire-skip', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('an optional item skipped on purpose', async function () {
    await render(
      <template>
        <QuestionnaireSkip />
        <Toaster />
      </template>,
    )
    const q = new QuestionnaireHarness()
    // a required item has no Skip
    await q.read('canSkip').should.be.false()
    await q.choose('fix')
    await q.next()
    await q.read('canSkip').should.be.true()
    await q.next()
    // an unanswered optional item stays…
    await q.read('activeItem').should.equal('constraints')
    await q.skip()
    // …until it is skipped
    await q.read('status', 'constraints').should.equal('skipped')
    await q.choose('both')
    await q.submit()
    await new ToasterHarness()
      .toast()
      .read('description')
      .should.equal('Task: fix · Constraints: Skipped · Review: both')
    await a11yAudit()
  })
})

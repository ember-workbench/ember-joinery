import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { QuestionnaireHarness, ToasterHarness, setupToaster } from '@ember-joinery/test-support'
import QuestionnaireConditional from 'docs-app/examples/questionnaire-conditional'

module('Example | questionnaire-conditional', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('the environment question applies to cloud runs only', async function () {
    await render(
      <template>
        <QuestionnaireConditional />
        <Toaster />
      </template>,
    )
    const q = new QuestionnaireHarness()
    await q.read('isChecked', 'local').should.be.true()
    await q.read('progressText').should.equal('Question 1 of 2')
    await q.next()
    // a local run passes the environment
    await q.read('activeItem').should.equal('approval')
    await q.previous()
    await q.choose('cloud')
    await q.read('progressText').should.equal('Question 1 of 3')
    await q.next()
    await q.read('activeItem').should.equal('environment')
    await q.choose('staging')
    await q.next()
    await q.choose('commands')
    await q.submit()
    await new ToasterHarness()
      .toast()
      .read('description')
      .should.equal('Runtime: cloud · Environment: staging · Approval: commands')
    await a11yAudit()
  })
})

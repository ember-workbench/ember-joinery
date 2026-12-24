import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import {
  QuestionnaireHarness,
  ToasterHarness,
  setupToaster,
  the,
} from '@ember-joinery/test-support'
import QuestionnaireDemo from 'docs-app/examples/questionnaire-demo'

module('Example | questionnaire-demo', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('three questions: one answer or your own, several or none, then one', async function () {
    // The app renders its Toaster once, in its application template; a test renders its own.
    await render(
      <template>
        <QuestionnaireDemo />
        <Toaster />
      </template>,
    )
    const q = new QuestionnaireHarness()
    await q.read('progressText').should.equal('Question 1 of 3')
    await q.read('title').should.equal('What should the agent build next?')
    // letter shortcuts
    await the(q.choices().map(value => q.shortcut(value))).should.eql(['A', 'B', 'C'])
    await q.next()
    // it must be answered
    await q.read('error').should.equal('Choose an answer to continue.')
    await q.press('b')
    // B picks the second
    await q.read('isChecked', 'approvals').should.be.true()
    await q.next()

    await q.read('activeItem').should.equal('signals')
    // an optional item can be skipped
    await q.read('canSkip').should.be.true()
    await q.choose('decisions')
    await q.choose('risks')
    await q.next()

    await q.read('activeItem').should.equal('timing')
    await q.choose('now')
    await the(q.button('submit').textContent?.trim()).should.equal('Save plan')
    await q.submit()
    const toast = new ToasterHarness().toast()
    await toast.read('title').should.equal('Agent plan saved')
    await toast
      .read('description')
      .should.equal('Direction: approvals · Progress signals: decisions, risks · Timing: now')
    await a11yAudit()
  })
})

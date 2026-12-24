import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import {
  ButtonHarness,
  DialogHarness,
  QuestionnaireHarness,
  ToasterHarness,
  setupToaster,
} from '@ember-joinery/test-support'
import QuestionnaireDialog from 'docs-app/examples/questionnaire-dialog'

module('Example | questionnaire-dialog', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('a questionnaire in a dialog, named by the question it shows', async function () {
    await render(
      <template>
        <QuestionnaireDialog />
        <Toaster />
      </template>,
    )
    const dialog = new DialogHarness()
    await new ButtonHarness().click()
    await dialog.read('isOpen').should.be.true()
    const q = new QuestionnaireHarness({ within: dialog })
    await dialog.read('label').should.equal('Which files are in scope?')
    await q.read('progressText').should.equal('Question 1 of 2')
    await q.choose('feature')
    await q.next()
    // the next question names it
    await dialog.read('label').should.equal('How much verification is needed?')
    await q
      .read('describedBy')
      .should.equal('Choose the checks the agent should run before handoff.')
    await q.choose('package')
    await q.submit()
    // sending the answer closes it
    await dialog.read('isOpen').should.be.false()
    await new ToasterHarness()
      .toast()
      .read('description')
      .should.equal('Scope: feature · Verification: package')
    await a11yAudit()
  })
})

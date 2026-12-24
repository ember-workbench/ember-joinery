import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { ToasterHarness, setupToaster } from '@ember-joinery/test-support'
import QuestionnaireResume from 'docs-app/examples/questionnaire-resume'
import { Questionnaire } from 'docs-app/tests/helpers/harnesses/examples/questionnaire-resume'

module('Example | questionnaire-resume', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('saved answers come back, and a reset restores them', async function () {
    await render(
      <template>
        <QuestionnaireResume />
        <Toaster />
      </template>,
    )
    const q = new Questionnaire()
    // it resumes on the saved item
    await q.read('activeItem').should.equal('verification')
    await q.read('checked').should.eql(['tests', 'typecheck'])
    await q.read('checked', 'change').should.eql(['incremental'])
    await q.choose('manual')
    await q.next()
    await q.read('answer').should.equal('Keep the existing public API stable.')
    await q.fillIn('Ship behind a flag.')

    await q.reset()
    await new ToasterHarness().toast().read('title').should.equal('Saved answers restored')
    await q.read('activeItem').should.equal('verification')
    await q.read('checked').should.eql(['tests', 'typecheck'])
    await q.read('answer', 'notes').should.equal('Keep the existing public API stable.')
    await a11yAudit()
  })
})

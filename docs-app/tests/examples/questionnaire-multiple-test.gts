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
import QuestionnaireMultiple from 'docs-app/examples/questionnaire-multiple'

module('Example | questionnaire-multiple', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('checkboxes: every source that applies', async function () {
    await render(
      <template>
        <QuestionnaireMultiple />
        <Toaster />
      </template>,
    )
    const q = new QuestionnaireHarness()
    await q.read('isMultiple').should.be.true()
    await the(q.choiceInput('source').type).should.equal('checkbox')
    await q.choose('source')
    await q.choose('history')
    await q.submit()
    await new ToasterHarness().toast().read('description').should.equal('Context: source, history')
    await a11yAudit()
  })
})

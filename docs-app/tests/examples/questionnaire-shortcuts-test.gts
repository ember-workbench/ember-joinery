import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import {
  NativeSelectHarness,
  QuestionnaireHarness,
  setupToaster,
} from '@ember-joinery/test-support'
import QuestionnaireShortcuts from 'docs-app/examples/questionnaire-shortcuts'

module('Example | questionnaire-shortcuts', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('letters, numbers or no shortcuts', async function () {
    await render(
      <template>
        <QuestionnaireShortcuts />
        <Toaster />
      </template>,
    )
    const q = new QuestionnaireHarness()
    await q.read('shortcut', 'patch').should.equal('C')
    const style = new NativeSelectHarness()
    await style.select('numbers')
    await q.read('shortcut', 'patch').should.equal('3')
    await q.focusChoice('inspect')
    await q.press('2')
    await q.read('isChecked', 'tests').should.be.true()
    await style.select('none')
    await q.read('shortcut', 'patch').should.be.null()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { QuestionnaireHarness } from '@ember-joinery/test-support'
import QuestionnaireHeadless from 'docs-app/examples/questionnaire-headless'

module('Example | questionnaire-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('the headless parts, styled by the page, with the same behaviour', async function () {
    await render(<template><QuestionnaireHeadless /></template>)
    const q = new QuestionnaireHarness()
    // no styled slots
    await q.attributeOf('form', 'data-slot').should.be.null()
    await q.read('progressText').should.equal('Question 1 of 2')
    await q.read('shortcut', 'questions').should.equal('B')
    await q.next()
    await q.read('error').should.equal('Choose an answer to continue.')
    await q.focusChoice('delegation')
    await q.press('b')
    await q.read('isChecked', 'questions').should.be.true()
    await q.next()
    await q.read('activeItem').should.equal('detail')
    await q.read('canSkip').should.be.true()
    await a11yAudit()
  })
})

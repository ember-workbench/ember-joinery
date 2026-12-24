import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { setupToaster } from '@ember-joinery/test-support'
import QuestionnaireProgress from 'docs-app/examples/questionnaire-progress'
import { SegmentedQuestionnaire } from 'docs-app/tests/helpers/harnesses/examples/questionnaire-progress'

module('Example | questionnaire-progress', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('a progress of segments, one filled per item done', async function () {
    await render(
      <template>
        <QuestionnaireProgress />
        <Toaster />
      </template>,
    )
    const q = new SegmentedQuestionnaire()
    await q.read('segments').should.have.length(4)
    await q.read('filled').should.have.length(1)
    await q.textOf('progress').should.equal('Checkpoint 1 of 4')
    // the progressbar still reads as one
    await q.read('progressText').should.equal('Question 1 of 4')
    await q.choose('medium')
    await q.next()
    await q.read('filled').should.have.length(2)
    await q.textOf('progress').should.equal('Checkpoint 2 of 4')
    await a11yAudit()
  })
})

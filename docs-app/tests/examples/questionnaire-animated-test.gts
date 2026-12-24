import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { QuestionnaireHarness, setupToaster, the } from '@ember-joinery/test-support'
import QuestionnaireAnimated from 'docs-app/examples/questionnaire-animated'

module('Example | questionnaire-animated', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('the active item animates in; progress and actions stay put', async function () {
    await render(
      <template>
        <QuestionnaireAnimated />
        <Toaster />
      </template>,
    )
    const q = new QuestionnaireHarness()
    const reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    // data-active:animate-in, unless motion is reduced
    const animation = await q.styleOf(q.item(), 'animation-name')
    await the(animation === 'enter').should.equal(!reduce)
    await q.choose('debug')
    await q.next()
    await q.read('activeItem').should.equal('review')
    await q.styleOf('progress', 'animation-name').should.equal('none')
    await a11yAudit()
  })
})

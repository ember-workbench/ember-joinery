import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { QuestionnaireHarness, setupToaster } from '@ember-joinery/test-support'
import QuestionnaireControlled from 'docs-app/examples/questionnaire-controlled'
import { ExamplePage } from 'docs-app/tests/helpers/harnesses/examples/questionnaire-controlled'

module('Example | questionnaire-controlled', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('the host shows the item it holds', async function () {
    await render(
      <template>
        <QuestionnaireControlled />
        <Toaster />
      </template>,
    )
    const q = new QuestionnaireHarness()
    const page = new ExamplePage()
    await page.textOf('status').should.equal('Current checkpoint: Change scope')
    await q.choose('tests')
    await q.next()
    await q.read('activeItem').should.equal('checks')
    // @onItemChange
    await page.textOf('status').should.equal('Current checkpoint: Verification')
    await q.previous()
    await page.textOf('status').should.equal('Current checkpoint: Change scope')
    await a11yAudit()
  })
})

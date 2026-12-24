import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import {
  CardHarness,
  QuestionnaireHarness,
  ToasterHarness,
  setupToaster,
} from '@ember-joinery/test-support'
import QuestionnaireValidation from 'docs-app/examples/questionnaire-validation'

module('Example | questionnaire-validation', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('your own validation sends the questionnaire back to the invalid item', async function () {
    await render(
      <template>
        <QuestionnaireValidation />
        <Toaster />
      </template>,
    )
    const q = new QuestionnaireHarness()
    // in a card
    await new CardHarness().read('exists').should.be.true()
    // a progress of its own
    await q.textOf('progress').should.equal('1 / 2')
    await q.choose('summary')
    await q.next()
    await q.choose('public')
    await q.submit()
    // back to the item the schema rejected
    await q.read('activeItem').should.equal('detail')
    await q.read('isInvalid').should.be.true()
    await q
      .read('error')
      .should.equal('Public answers need enough context. Choose a complete answer.')
    await q.read('isItemFocused').should.be.true()
    await q.choose('complete')
    // choosing again clears the error
    await q.read('isInvalid').should.be.false()
    await q.next()
    await q.submit()
    await new ToasterHarness()
      .toast()
      .read('description')
      .should.equal('Detail: complete · Audience: public')
    await a11yAudit()
  })
})

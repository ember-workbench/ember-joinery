import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, IconHarness, ItemHarness } from '@ember-joinery/test-support'
import ItemDemo from 'docs-app/examples/item-demo'

module('Example | item-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('an item with an action, and a small one that is a link', async function () {
    await render(<template><ItemDemo /></template>)
    const [basic, verified] = ItemHarness.findAll()

    await basic!.read('variant').should.equal('outline')
    await basic!.read('title').should.equal('Basic Item')
    await basic!.read('description').should.equal('A simple item with title and description.')
    const action = basic!.find(ButtonHarness)
    await action.read('label').should.equal('Action')
    await action.read('size').should.equal('sm')

    await verified!.read('size').should.equal('sm')
    await verified!.read('isLink').should.be.true()
    await verified!.read('href').should.equal('#')
    await verified!.read('title').should.equal('Your profile has been verified.')
    const [badge, chevron] = verified!.findAll(IconHarness)
    // size-5
    await badge!.styleOf('element', 'width').should.equal('20px')
    // size-4
    await chevron!.styleOf('element', 'width').should.equal('16px')
    await a11yAudit()
  })
})

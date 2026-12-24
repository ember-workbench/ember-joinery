import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ButtonHarness, ItemHarness, the } from '@ember-joinery/test-support'
import ItemRtl from 'docs-app/examples/item-rtl'

module('Example | item-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the actions are on the left', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><ItemRtl /></DirectionProvider>
      </template>,
    )
    const [basic, verified] = ItemHarness.findAll()
    await basic!.read('title').should.equal('عنصر أساسي')
    await basic!.find(ButtonHarness).read('label').should.equal('إجراء')
    const content = await basic!.boxOf('content')
    const actions = await basic!.boxOf('actions')
    // the action is on the left
    await the(actions.left < content.left).should.be.true()

    await verified!.read('isLink').should.be.true()
    const media = await verified!.boxOf('media')
    // the badge on the right
    await the(media.left > (await verified!.boxOf('actions')).left).should.be.true()
    await a11yAudit()
  })
})

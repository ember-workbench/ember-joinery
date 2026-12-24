import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { AlertDialogHarness, the } from '@ember-joinery/test-support'
import AlertDialogRtl from 'docs-app/examples/alert-dialog-rtl'

module('Example | alert-dialog-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, in Arabic', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><AlertDialogRtl /></DirectionProvider>
      </template>,
    )
    const [normal, small] = AlertDialogHarness.findAll()

    await normal!.open()
    await normal!.read('label').should.equal('هل أنت متأكد تمامًا؟')
    await normal!.styleOf('content', 'direction').should.equal('rtl')
    const cancel = await normal!.boxOf('cancelButton')
    const action = await normal!.boxOf('actionButton')
    // the buttons run right to left
    await the(cancel.left > action.left).should.be.true()
    await a11yAudit()
    await normal!.cancel()

    await small!.open()
    await small!.attributeOf('content', 'data-size').should.equal('sm')
    await small!.read('label').should.equal('السماح للملحق بالاتصال؟')
    await a11yAudit()
    await small!.pressEscape()
    await small!.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

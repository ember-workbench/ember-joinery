import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertDialogHarness, the } from '@ember-joinery/test-support'
import AlertDialogSmall from 'docs-app/examples/alert-dialog-small'

module('Example | alert-dialog-small', function (hooks) {
  setupRenderingTest(hooks)

  test('the small size puts its two buttons side by side', async function () {
    await render(<template><AlertDialogSmall /></template>)
    const alert = new AlertDialogHarness()
    await alert.open()
    await alert.attributeOf('content', 'data-size').should.equal('sm')
    await alert.read('label').should.equal('Allow accessory to connect?')

    const cancel = await alert.boxOf('cancelButton')
    const allow = await alert.boxOf('actionButton')
    // on one row
    await the(Math.round(cancel.top)).should.equal(Math.round(allow.top))
    // in equal columns
    await the(Math.round(cancel.width)).should.equal(Math.round(allow.width))
    await a11yAudit()

    await alert.pressEscape()
    await alert.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

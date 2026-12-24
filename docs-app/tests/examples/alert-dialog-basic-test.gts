import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertDialogHarness, the } from '@ember-joinery/test-support'
import AlertDialogBasic from 'docs-app/examples/alert-dialog-basic'

module('Example | alert-dialog-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('a press outside keeps it; Cancel closes it', async function () {
    await render(<template><AlertDialogBasic /></template>)
    const alert = new AlertDialogHarness()
    await alert.open()
    await alert.read('label').should.equal('Are you absolutely sure?')
    await the(alert.cancelButton.textContent?.trim()).should.equal('Cancel')
    await the(alert.actionButton.textContent?.trim()).should.equal('Continue')

    await alert.pressOutside()
    // it waits for an answer
    await alert.read('isOpen').should.be.true()
    await a11yAudit()

    await alert.cancel()
    await alert.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

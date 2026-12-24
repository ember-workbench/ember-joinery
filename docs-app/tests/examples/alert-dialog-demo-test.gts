import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertDialogHarness } from '@ember-joinery/test-support'
import AlertDialogDemo from 'docs-app/examples/alert-dialog-demo'

module('Example | alert-dialog-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('it asks before it goes on, with focus on Cancel', async function () {
    await render(<template><AlertDialogDemo /></template>)
    const alert = new AlertDialogHarness()
    await alert.textOf('trigger').should.equal('Show Dialog')

    await alert.open()
    await alert.read('role').should.equal('alertdialog')
    await alert.read('label').should.equal('Are you absolutely sure?')
    await alert
      .read('descriptionText')
      .should.equal(
        'This action cannot be undone. This will permanently delete your account from our servers.',
      )
    // Cancel, the safe choice, has focus
    await alert.isFocusedAt('cancelButton').should.be.true()
    await a11yAudit()

    await alert.confirm()
    // Continue closes it
    await alert.read('isOpen').should.be.false()
    // and focus goes back to the trigger
    await alert.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})

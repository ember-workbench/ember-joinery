import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertDialogHarness } from '@ember-joinery/test-support'
import AlertDialogHeadless from 'docs-app/examples/alert-dialog-headless'

module('Example | alert-dialog-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('it waits for an answer, with focus on the safe one', async function () {
    await render(<template><AlertDialogHeadless /></template>)
    const alert = new AlertDialogHarness()
    await alert.open()
    await alert.read('role').should.equal('alertdialog')
    await alert.isFocusedAt('cancelButton').should.be.true()
    await alert.textOf('cancelButton').should.equal('Keep it')

    await alert.pressOutside()
    // a press outside keeps it
    await alert.read('isOpen').should.be.true()
    await a11yAudit()

    await alert.confirm()
    await alert.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

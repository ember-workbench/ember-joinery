import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness } from '@ember-joinery/test-support'
import AlertDialogDestructive from 'docs-app/examples/alert-dialog-destructive'
import { DeleteChatDialog } from 'docs-app/tests/helpers/harnesses/examples/alert-dialog-destructive'

module('Example | alert-dialog-destructive', function (hooks) {
  setupRenderingTest(hooks)

  test('a destructive trigger and action, and a link in the description', async function () {
    await render(<template><AlertDialogDestructive /></template>)
    const alert = new DeleteChatDialog()
    await alert.open()
    await alert.read('label').should.equal('Delete chat?')
    await alert.textOf('descriptionLink').should.equal('Settings')

    // The trigger, then the content's two buttons, all Buttons.
    const [trigger, cancel, remove] = alert.findAll(ButtonHarness)
    await trigger!.read('label').should.equal('Delete Chat')
    await trigger!.read('variant').should.equal('destructive')
    await cancel!.read('variant').should.equal('outline')
    await remove!.read('variant').should.equal('destructive')
    await remove!.read('label').should.equal('Delete')
    await a11yAudit()

    await remove!.click()
    await alert.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

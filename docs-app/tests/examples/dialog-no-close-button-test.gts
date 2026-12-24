import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DialogHarness } from '@ember-joinery/test-support'
import DialogNoCloseButton from 'docs-app/examples/dialog-no-close-button'

module('Example | dialog-no-close-button', function (hooks) {
  setupRenderingTest(hooks)

  test('no close button: Escape or a press outside closes it', async function () {
    await render(<template><DialogNoCloseButton /></template>)
    const dialog = new DialogHarness()
    await dialog.open()
    await dialog.read('closeButton').should.be.null()
    await dialog.read('label').should.equal('No Close Button')
    // focus is inside, on the dialog itself
    await dialog.read('hasFocus').should.be.true()
    await a11yAudit()

    await dialog.pressEscape()
    await dialog.read('isOpen').should.be.false()
    await dialog.isFocusedAt('trigger').should.be.true()

    await dialog.open()
    await dialog.pressOutside()
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

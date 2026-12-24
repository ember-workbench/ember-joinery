import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertDialogHarness, IconHarness } from '@ember-joinery/test-support'
import AlertDialogMedia from 'docs-app/examples/alert-dialog-media'

/** The dialog's icon, with the media element around it. */
class MediaIcon extends IconHarness {
  get container(): HTMLElement {
    return this.element.parentElement!
  }
}

module('Example | alert-dialog-media', function (hooks) {
  setupRenderingTest(hooks)

  test('an icon above the title, hidden from screen readers', async function () {
    await render(<template><AlertDialogMedia /></template>)
    const alert = new AlertDialogHarness()
    await alert.textOf('trigger').should.equal('Share Project')
    await alert.open()

    await alert.read('label').should.equal('Share this project?')
    const icon = alert.find(MediaIcon)
    await icon.read('isDecorative').should.be.true()
    await icon.attributeOf('container', 'data-slot').should.equal('alert-dialog-media')
    // the media sizes it
    await icon.styleOf('element', 'width').should.equal('24px')
    await a11yAudit()

    await alert.confirm()
    await alert.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

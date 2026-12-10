import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import DialogCloseButton from 'docs-app/examples/dialog-close-button'
import { ShareDialog } from 'docs-app/tests/helpers/harnesses/examples/dialog-close-button'

module('Example | dialog-close-button', function (hooks) {
  setupRenderingTest(hooks)

  test('a read-only link to share, and a Close button of its own', async function () {
    await render(<template><DialogCloseButton /></template>)
    const dialog = new ShareDialog()
    await dialog.textOf('trigger').should.equal('Share')
    await dialog.open()
    await dialog.read('label').should.equal('Share link')
    await dialog
      .read('descriptionText')
      .should.equal('Anyone who has this link will be able to view this.')

    await dialog.link.read('value').should.equal('https://ui.shadcn.com/docs/installation')
    await dialog.link.read('isReadOnly').should.be.true()
    // its label names it
    await dialog.link.read('label').should.equal('Link')
    // sr-only: the label is not seen
    await dialog.read('labelWidth').should.equal(1)
    // focus goes to the first thing in it, the link
    await dialog.link.read('isFocused').should.be.true()
    // the corner close button stays
    await dialog.read('closeButton').should.not.be.null()
    await a11yAudit()

    await dialog.footerClose.click()
    // the footer's Close closes it
    await dialog.read('isOpen').should.be.false()
    await dialog.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})

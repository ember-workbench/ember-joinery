import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AttachmentHarness, DialogHarness } from '@ember-joinery/test-support'
import AttachmentTriggerDemo from 'docs-app/examples/attachment-trigger'

module('Example | attachment-trigger', function (hooks) {
  setupRenderingTest(hooks)

  test('the card opens a preview dialog, and its actions stay clickable above it', async function () {
    await render(<template><AttachmentTriggerDemo /></template>)
    const attachment = new AttachmentHarness()
    const dialog = new DialogHarness()
    await attachment.read('triggerLabel').should.equal('Preview research-summary.pdf')
    await attachment.read('actionLabels').should.eql(['Copy link', 'Remove research-summary.pdf'])

    await attachment.action('Copy link').click()
    // an action does not open the preview
    await dialog.read('isOpen').should.be.false()

    await attachment.open()
    await dialog.read('isOpen').should.be.true()
    await dialog.read('label').should.equal('research-summary.pdf')
    await a11yAudit()
    await dialog.pressEscape()
    await dialog.read('isOpen').should.be.false()
    // focus is back on the card
    await attachment.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})

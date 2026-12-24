import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AttachmentGroupHarness, the } from '@ember-joinery/test-support'
import AttachmentGroupDemo from 'docs-app/examples/attachment-group'

module('Example | attachment-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a row that scrolls across, to an attachment out of sight when its action takes focus', async function () {
    await render(<template><AttachmentGroupDemo /></template>)
    const group = new AttachmentGroupHarness()
    await group
      .read('titles')
      .should.eql(['briefing-notes.pdf', 'workspace.png', 'customers.csv', 'renderer.tsx'])
    await the(group.attachments.map(attachment => attachment.mediaVariant)).should.eql([
      'icon',
      'image',
      'icon',
      'icon',
    ])
    // four wide cards in a narrow row
    await group.read('isScrollable').should.be.true()
    await group.read('scrollOffset').should.equal(0)
    const last = group.attachments.at(-1)!
    await last.read('actionLabels').should.eql(['Remove renderer.tsx'])
    await last.actions[0]!.focus()
    await settled()
    // the row scrolled to it
    await the(group.scrollOffset > 0).should.be.true()
    await a11yAudit()
  })
})

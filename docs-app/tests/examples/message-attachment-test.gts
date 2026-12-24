import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AttachmentHarness, MessageHarness } from '@ember-joinery/test-support'
import MessageAttachment from 'docs-app/examples/message-attachment'

module('Example | message-attachment', function (hooks) {
  setupRenderingTest(hooks)

  test('an image sent with a message, and a file sent back', async function () {
    await render(<template><MessageAttachment /></template>)
    const [sent, reply, thanks] = MessageHarness.findAll()
    await sent!.read('align').should.equal('end')
    const image = sent!.find(AttachmentHarness)
    await image.read('orientation').should.equal('vertical')
    await image.read('imageAlt').should.equal('Workspace')
    await sent!.bubbles[0]!.read('text').should.equal(
      "Here's the image. Can you add it to the PDF? Use it for the cover page.",
    )

    await reply!.read('align').should.equal('start')
    const file = reply!.find(AttachmentHarness)
    await file.read('title').should.equal('sales-dashboard.pdf')
    await file.read('description').should.equal('PDF · 2.4 MB')
    const download = file.action('Download')
    await download.read('variant').should.equal('secondary')
    await download.read('size').should.equal('icon-sm')
    await download.attributeOf('element', 'title').should.equal('Download')
    await download.attributeOf('element', 'type').should.equal('button')
    await thanks!.bubbles[0]!.read('text').should.equal('Thanks. Looks good.')
    await a11yAudit()
  })
})

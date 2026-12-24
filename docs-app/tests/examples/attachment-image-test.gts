import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AttachmentGroupHarness, tab } from '@ember-joinery/test-support'
import AttachmentImage from 'docs-app/examples/attachment-image'

module('Example | attachment-image', function (hooks) {
  setupRenderingTest(hooks)

  test('image attachments that open their image, with an action of their own each', async function () {
    await render(<template><AttachmentImage /></template>)
    const [workspace, desk, office] = new AttachmentGroupHarness().attachments
    for (const image of [workspace!, desk!, office!]) {
      await image.read('orientation').should.equal('vertical')
      await image.read('mediaVariant').should.equal('image')
      await image.tagNameOf('trigger').should.equal('a')
      await image.attributeOf('trigger', 'target').should.equal('_blank')
      // it links to the image
      await image.read('href').should.equal(await image.attributeOf('image', 'src'))
    }
    await workspace!.read('triggerLabel').should.equal('Open workspace.png')
    await desk!.read('actionLabels').should.eql(['Remove desk-reference.jpg'])

    // The action comes before the link, and each stays reachable.
    await tab()
    await workspace!.actions[0]!.isFocusedAt().should.be.true()
    await tab()
    await workspace!.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})

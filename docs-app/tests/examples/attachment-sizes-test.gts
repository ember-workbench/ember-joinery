import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AttachmentHarness, the } from '@ember-joinery/test-support'
import AttachmentSizes from 'docs-app/examples/attachment-sizes'

module('Example | attachment-sizes', function (hooks) {
  setupRenderingTest(hooks)

  test('the three sizes, each smaller than the last', async function () {
    await render(<template><AttachmentSizes /></template>)
    const [standard, small, tiny] = AttachmentHarness.findAll()
    await the(
      [standard!, small!, tiny!].map(attachment => [attachment.size, attachment.title]),
    ).should.eql([
      ['default', 'Default attachment'],
      ['sm', 'Small attachment'],
      ['xs', 'Extra small attachment'],
    ])
    // the smallest shows a title only
    await tiny!.read('description').should.equal('')
    const width = (attachment: AttachmentHarness) => attachment.media.offsetWidth
    await the(width(standard!) > width(small!) && width(small!) > width(tiny!)).should.be.true()
    await a11yAudit()
  })
})

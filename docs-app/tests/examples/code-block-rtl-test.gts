import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockRtl from 'docs-app/examples/code-block-rtl'

module('Example | code-block-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('an Arabic page: the header right to left, the code left to right', async function () {
    await render(<template><CodeBlockRtl /></template>)
    const block = new CodeBlockHarness()
    await block.read('title').should.equal('الطرفية')
    await block.styleOf('element', 'direction').should.equal('rtl')
    await block.styleOf('content', 'direction').should.equal('ltr')

    const title = await block.boxOf(block.part('title'))
    const copy = await block.boxOf('copyButton')
    // the copy button is at the inline end, on the left
    await the(copy.right < title.left).should.be.true()
    await block.read('copyLabel').should.equal('Copy')
    await the(block.lines.map(line => [line.number, line.text])).should.eql([
      [1, 'pnpm add ai @ai-sdk/react zod'],
      [2, 'pnpm dev'],
    ])
    await block.read('isHighlighted').should.be.true()
    await a11yAudit()
  })
})

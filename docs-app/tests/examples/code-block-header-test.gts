import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { IconHarness, the } from '@ember-joinery/test-support'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'
import CodeBlockHeader from 'docs-app/examples/code-block-header'

module('Example | code-block-header', function (hooks) {
  setupRenderingTest(hooks)
  const clipboard = setupClipboard(hooks)

  test('a titled header whose copy button copies the command, not the output', async function () {
    await render(<template><CodeBlockHeader /></template>)
    const block = new CodeBlockHarness()

    await block.read('title').should.equal('Terminal')
    // the title's icon is decoration
    await block.find(IconHarness).read('isDecorative').should.be.true()
    await the(block.lines[0]!.text).should.equal('$ pnpm add ai @ai-sdk/react zod')
    await block.read('hasFloatingActions').should.be.false()

    await block.copy()
    await the(clipboard.text).should.equal('pnpm add ai @ai-sdk/react zod')
    await block.read('isCopied').should.be.true()
    await block.read('status').should.equal('Copied')
    await a11yAudit()
  })
})

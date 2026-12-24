import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'
import CodeBlockAnsi from 'docs-app/examples/code-block-ansi'

module('Example | code-block-ansi', function (hooks) {
  setupRenderingTest(hooks)
  const clipboard = setupClipboard(hooks)

  test('terminal output in its own colours, copied without the escape codes', async function () {
    await render(<template><CodeBlockAnsi /></template>)
    const block = new CodeBlockHarness()
    await block.read('isHighlighted').should.be.true()
    // no escape codes show
    await the(block.lines[1]!.text).should.equal('✓ src/format.test.ts (4 tests)')
    const [pass] = block.tokens(1)
    const [fail] = block.tokens(3)
    await the(pass!.text).should.equal('✓')
    await the(fail!.text).should.equal('✗')
    // green and red
    await the(pass!.color).should.not.equal(fail!.color)
    await block.read('isWrapped').should.be.true()

    await block.copy()
    // the plain text
    await the(clipboard.text).should.equal(block.code)
    await the(Boolean(clipboard.text?.includes('\x1b'))).should.be.false()
    await a11yAudit()
  })
})

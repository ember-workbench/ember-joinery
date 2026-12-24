import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'
import CodeBlockDiff from 'docs-app/examples/code-block-diff'

module('Example | code-block-diff', function (hooks) {
  setupRenderingTest(hooks)
  const clipboard = setupClipboard(hooks)

  test('a patch: one line removed and three added, each with its marker', async function () {
    await render(<template><CodeBlockDiff /></template>)
    const block = new CodeBlockHarness()
    await block.read('title').should.equal('components/greeting.tsx')
    await block.read('removedLines').should.eql([1])
    await block.read('addedLines').should.eql([2, 3, 4])
    // the marker isn't part of the code
    await the(block.lines[1]!.text).should.equal('  return <p>Hello, {name}</p>')
    const lines = block.parts('line')
    await block.styleOf(lines[1]!, 'content', '::after').should.equal('"−"')
    await block.styleOf(lines[2]!, 'content', '::after').should.equal('"+"')

    await block.copy()
    // copy copies the patch
    await the(clipboard.text?.includes('-  return <p>Hello, {name}</p>')).should.be.true()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockStartLine from 'docs-app/examples/code-block-start-line'

module('Example | code-block-start-line', function (hooks) {
  setupRenderingTest(hooks)

  test('a snippet from the middle of a file, numbered from line 995', async function () {
    await render(<template><CodeBlockStartLine /></template>)
    const block = new CodeBlockHarness()
    await block.read('title').should.equal('app/dashboard/page.tsx')
    await block.read('startLine').should.equal(995)
    await the(block.lines[0]!.number).should.equal(995)
    await the(block.lines.at(-1)!.number).should.equal(1005)
    await block.read('isHighlighted').should.be.true()
    // The gutter grows to fit four digits, so the code still lines up.
    const first = block.parts('line')[0]!
    const gutter = Number.parseFloat(await block.styleOf(first, 'width', '::before'))
    // `the gutter is wider than its min-w-6 (${gutter}px)`
    await the(gutter > 24).should.be.true()
    await a11yAudit()
  })
})

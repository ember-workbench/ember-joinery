import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockHighlightedLines from 'docs-app/examples/code-block-highlighted-lines'

module('Example | code-block-highlighted-lines', function (hooks) {
  setupRenderingTest(hooks)

  test('two lines called out', async function () {
    await render(<template><CodeBlockHighlightedLines /></template>)
    const block = new CodeBlockHarness()
    await block.read('highlightedLines').should.eql([2, 3])
    await the(block.highlightedLines.map(index => block.lines[index]!.text.trim())).should.eql([
      'reactCompiler: true,',
      'viewTransition: true,',
    ])
    const [, , look] = block.parts('line')
    const [plain] = block.parts('line')
    const plainBackground = await block.styleOf(plain!, 'background-color')
    // tinted
    await block.styleOf(look!, 'background-color').should.not.equal(plainBackground)
    await a11yAudit()
  })
})

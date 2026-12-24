import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockBasic from 'docs-app/examples/code-block-basic'

module('Example | code-block-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('build output as one plain string', async function () {
    await render(<template><CodeBlockBasic /></template>)
    const block = new CodeBlockHarness()

    await the(block.lines[0]!.text).should.equal('$ pnpm build')
    await the(block.lines.at(-1)!.text).should.equal(
      '└ ƒ /api/chat             141 B         102 kB',
    )
    await block.read('lines').should.have.length(10)
    await block.read('isNumbered').should.be.false()
    await block.read('isHighlighted').should.be.false()
    // no header
    await block.read('title').should.be.null()
    await a11yAudit()
  })
})

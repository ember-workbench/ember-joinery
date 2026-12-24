import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockHeight from 'docs-app/examples/code-block-height'

module('Example | code-block-height', function (hooks) {
  setupRenderingTest(hooks)

  test('forty log lines in a capped block that scrolls', async function () {
    await render(<template><CodeBlockHeight /></template>)
    const block = new CodeBlockHarness()
    await block.read('lines').should.have.length(40)
    // max-h-48
    await block.styleOf('content', 'max-height').should.equal('192px')
    // it scrolls inside
    await the(block.content.scrollHeight > block.content.clientHeight).should.be.true()
    // scroll-fade-y fades its edges
    await block.styleOf('content', 'mask-image').should.not.equal('none')
    await block.focusContent()
    // a keyboard can scroll it
    await block.isFocusedAt('content').should.be.true()
    await a11yAudit()
  })
})

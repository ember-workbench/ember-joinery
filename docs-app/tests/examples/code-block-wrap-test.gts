import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockWrap from 'docs-app/examples/code-block-wrap'

module('Example | code-block-wrap', function (hooks) {
  setupRenderingTest(hooks)

  test('the same error, scrolling and wrapped', async function () {
    await render(<template><CodeBlockWrap /></template>)
    const [scrolls, wraps] = CodeBlockHarness.findAll()
    await scrolls!.read('isWrapped').should.be.false()
    // the first scrolls
    await the(scrolls!.content.scrollWidth > scrolls!.content.clientWidth).should.be.true()
    await wraps!.read('isWrapped').should.be.true()
    // the second wraps
    await the(wraps!.content.scrollWidth).should.equal(wraps!.content.clientWidth)
    await the(wraps!.content.clientHeight > scrolls!.content.clientHeight).should.be.true()
    await scrolls!.read('code').should.equal(wraps!.code)
    await a11yAudit()
  })
})

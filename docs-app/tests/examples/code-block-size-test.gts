import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockSize from 'docs-app/examples/code-block-size'

module('Example | code-block-size', function (hooks) {
  setupRenderingTest(hooks)

  test('the default size and sm, for tool output', async function () {
    await render(<template><CodeBlockSize /></template>)
    const [normal, small] = CodeBlockHarness.findAll()
    await normal!.read('size').should.equal('default')
    await small!.read('size').should.equal('sm')
    await normal!.styleOf('content', 'font-size').should.equal('14px')
    // text-xs
    await small!.styleOf('content', 'font-size').should.equal('12px')
    // tighter padding
    await the(
      Number.parseFloat(await small!.styleOf('content', 'padding-left')) <
        Number.parseFloat(await normal!.styleOf('content', 'padding-left')),
    ).should.be.true()
    await normal!.read('code').should.equal(small!.code)
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'
import CodeBlockActions from 'docs-app/examples/code-block-actions'

module('Example | code-block-actions', function (hooks) {
  setupRenderingTest(hooks)
  const clipboard = setupClipboard(hooks)

  test('a wrap toggle that starts on, a download button and a copy button', async function () {
    await render(<template><CodeBlockActions /></template>)
    const block = new CodeBlockHarness()
    const [wrap, download, copy] = ButtonHarness.findAll()

    await the([wrap!.label, download!.label, copy!.label]).should.eql([
      'Wrap lines',
      'Download',
      'Copy',
    ])
    await wrap!.read('isPressed').should.be.true()
    // the lint output wraps to start with
    await block.read('isWrapped').should.be.true()
    await wrap!.click()
    await wrap!.read('isPressed').should.be.false()
    // and scrolls once the toggle is off
    await block.read('isWrapped').should.be.false()

    await block.copy()
    await the(clipboard.text).should.equal(block.code)
    await the(block.code.startsWith('$ pnpm lint')).should.be.true()
    await a11yAudit()
  })
})

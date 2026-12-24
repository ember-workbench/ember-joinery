import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'
import CodeBlockFloatingActions from 'docs-app/examples/code-block-floating-actions'

/** The code block, with a check that its floating actions show. */
class FloatingCodeBlock extends CodeBlockHarness {
  /** Whether the floating actions are fully opaque. */
  get actionsShown(): boolean {
    return getComputedStyle(this.actions!).opacity === '1'
  }
}

module('Example | code-block-floating-actions', function (hooks) {
  setupRenderingTest(hooks)
  const clipboard = setupClipboard(hooks)

  test('without a header, the copy button floats and shows on focus', async function () {
    await render(<template><CodeBlockFloatingActions /></template>)
    const block = new FloatingCodeBlock()
    await block.read('hasFloatingActions').should.be.true()
    await block.read('header').should.be.null()

    await block.focusContent()
    await waitUntil(() => block.actionsShown, { timeout: 1000 })
    // focus inside shows it
    await block.styleOf('actions', 'opacity').should.equal('1')

    await block.copy()
    // all of the output
    await the(clipboard.text?.split('\n')).should.have.length(7)
    await a11yAudit()
  })
})

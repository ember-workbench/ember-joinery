import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'
import CodeBlockDemo from 'docs-app/examples/code-block-demo'

module('Example | code-block-demo', function (hooks) {
  setupRenderingTest(hooks)
  const clipboard = setupClipboard(hooks)

  test('a highlighted, numbered file with wrap, download and copy actions', async function () {
    await render(<template><CodeBlockDemo /></template>)
    const block = new CodeBlockHarness()

    await block.read('title').should.equal('app/api/chat/route.ts')
    // Shiki has coloured it
    await block.read('isHighlighted').should.be.true()
    await block.read('isNumbered').should.be.true()
    await block.read('lines').should.have.length(13)
    // the streamText call stands out
    await block.read('highlightedLines').should.eql([5, 6, 7, 8, 9])

    const [wrap, download] = ButtonHarness.findAll()
    await wrap!.read('label').should.equal('Wrap lines')
    await wrap!.read('isPressed').should.be.false()
    await block.read('isWrapped').should.be.false()
    await wrap!.click()
    // a toggle: aria-pressed says it is on
    await wrap!.read('isPressed').should.be.true()
    await block.read('isWrapped').should.be.true()

    // Download builds a file and clicks a link to it; catch the click instead of downloading.
    const { click } = HTMLAnchorElement.prototype
    let filename: string | undefined
    HTMLAnchorElement.prototype.click = function (this: HTMLAnchorElement) {
      filename = this.download
    }
    try {
      await download!.click()
    } finally {
      HTMLAnchorElement.prototype.click = click
    }
    await download!.read('label').should.equal('Download')
    await the(filename).should.equal('route.ts')

    await block.copy()
    // Copy copies the whole file
    await the(clipboard.text).should.equal(block.code)
    await block.read('copyLabel').should.equal('Copied')
    await a11yAudit()
  })
})

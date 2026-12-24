import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TraceCollapsibleHarness, the } from '@ember-joinery/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockTrace from 'docs-app/examples/code-block-trace'

/** A trace row, with the first element in its content. */
class TraceRow extends TraceCollapsibleHarness {
  get contentBody(): Element {
    return this.content.firstElementChild!
  }
}

module('Example | code-block-trace', function (hooks) {
  setupRenderingTest(hooks)

  test("small code blocks in a trace's rows, which keep their own text colour", async function () {
    await render(<template><CodeBlockTrace /></template>)
    const [ran, failed] = TraceRow.findAll()
    const output = ran!.find(CodeBlockHarness)
    await output.read('size').should.equal('sm')
    await output.read('isWrapped').should.be.true()
    // max-h-64
    await output.styleOf('content', 'max-height').should.equal('256px')
    await failed!.line.read('isError').should.be.true()
    const error = failed!.find(CodeBlockHarness)
    await error.read('variant').should.equal('destructive')
    await the(error.code.includes('EADDRINUSE')).should.be.true()
    // the block sets its own colour, not the trace content muted one
    const mutedColor = await ran!.styleOf('contentBody', 'color')
    await output.styleOf('element', 'color').should.not.equal(mutedColor)
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TraceHarness, the } from '@ember-joinery/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import TraceTurn from 'docs-app/examples/trace-turn'
import { TurnHarness } from 'docs-app/tests/helpers/harnesses/examples/trace-turn'

module('Example | trace-turn', function (hooks) {
  setupRenderingTest(hooks)

  test('a whole turn: a summary, its rows, and text between two traces', async function () {
    await render(<template><TraceTurn /></template>)
    const [turn, thought, commands, failed] = TurnHarness.findAll()
    await turn!.read('isOpen').should.be.true()
    await turn!.line.read('isError').should.be.true()
    await turn!.line.read('title').should.equal('Worked for 2m 4s, 1 command failed')
    await thought!.read('isOpen').should.be.false()
    await thought!.line.read('description').should.equal('12s')
    await commands!.read('isOpen').should.be.true()
    await commands!.line.read('isError').should.be.true()
    await failed!.open()
    const output = failed!.find(CodeBlockHarness)
    await output.read('variant').should.equal('destructive')
    await output.read('code').should.equal('command not found: pnpm')
    const traces = turn!.findAll(TraceHarness)
    // two at the top level of the turn, one nested
    await the(traces).should.have.length(3)
    await turn!
      .textOf('paragraph')
      .should.equal('Node is installed and pnpm is not. Reading the docs config.')
    await a11yAudit()
  })
})

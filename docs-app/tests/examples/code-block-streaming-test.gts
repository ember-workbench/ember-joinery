import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockStreaming from 'docs-app/examples/code-block-streaming'

module('Example | code-block-streaming', function (hooks) {
  setupRenderingTest(hooks)

  test('Replay streams five blocks in again, highlighting as they arrive', async function () {
    await render(<template><CodeBlockStreaming /></template>)
    // Replay comes after the blocks, so its position moves as they stream in: find it each time.
    const replay = () => ButtonHarness.findAll().at(-1)!
    // it starts complete
    await the(CodeBlockHarness.findAll()).should.have.length(5)
    await replay().read('label').should.equal('Replay')
    await replay().read('isDisabled').should.be.false()

    await replay().click()
    // Replay waits for the stream
    await replay().read('isDisabled').should.be.true()
    // the blocks arrive one by one
    await the(CodeBlockHarness.findAll().length < 5).should.be.true()
    const first = new CodeBlockHarness()
    await waitUntil(() => first.exists && first.lines[0]!.text.length > 0, { timeout: 5000 })
    // the first block can't be copied until it is whole
    await first.read('canCopy').should.be.false()

    await waitUntil(() => !replay().isDisabled, { timeout: 20000 })
    const [debounce, command, search, route, env] = CodeBlockHarness.findAll()
    await debounce!.read('title').should.equal('hooks/use-debounce.ts')
    await debounce!.read('canCopy').should.be.true()
    // a command, with no header
    await command!.read('title').should.be.null()
    await search!.read('removedLines').should.eql([2])
    await search!.read('addedLines').should.eql([3, 4])
    await route!.read('highlightedLines').should.eql([5, 6, 7, 8])
    await env!.read('code').should.equal('AI_GATEWAY_API_KEY=your-api-key')
    await route!.read('isHighlighted').should.be.true()
    await a11yAudit()
  })
})

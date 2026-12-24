import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MessageHarness, the } from '@ember-joinery/test-support'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'
import CodeBlockChat from 'docs-app/examples/code-block-chat'

module('Example | code-block-chat', function (hooks) {
  setupRenderingTest(hooks)
  const clipboard = setupClipboard(hooks)

  test('a question, and an answer with a code block between its paragraphs', async function () {
    await render(<template><CodeBlockChat /></template>)
    const [question, answer] = MessageHarness.findAll()

    await question!.read('align').should.equal('end')
    await question!.bubbles[0]!.read('text').should.equal('How do I stream a response?')

    await answer!.read('align').should.equal('start')
    // the answer is plain text, no bubble
    await answer!.read('bubbles').should.have.length(0)
    // gap-3
    await answer!.styleOf('content', 'row-gap').should.equal('12px')
    const block = answer!.find(CodeBlockHarness)
    await block.read('title').should.equal('app/api/chat/route.ts')
    await the(block.lines[0]!.text).should.equal('import { streamText } from "ai"')
    await answer!
      .textOf('content')
      .should.include('Create a route handler that returns the stream:')
    await answer!.textOf('content').should.include('The client reads it with useChat.')

    await block.copy()
    // it copies the code
    await the(clipboard.text?.startsWith('import { streamText } from "ai"')).should.be.true()
    await a11yAudit()
  })
})

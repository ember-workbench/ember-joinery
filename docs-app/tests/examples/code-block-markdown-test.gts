import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, MessageHarness, the } from '@ember-joinery/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockMarkdown from 'docs-app/examples/code-block-markdown'
import { chatTiming } from 'docs-app/examples/chat/scripted-chat'
import { ChatMessage } from 'docs-app/tests/helpers/harnesses/examples/code-block-markdown'

module('Example | code-block-markdown', function (hooks) {
  setupRenderingTest(hooks)
  hooks.beforeEach(() => void (chatTiming.scale = 0))
  hooks.afterEach(() => void (chatTiming.scale = 1))

  test("a reply's Markdown, its fenced code a Code Block", async function () {
    await render(<template><CodeBlockMarkdown /></template>)
    const [question, answer] = ChatMessage.findAll()
    await question!.read('align').should.equal('end')
    await question!.read('text').should.equal('How do I debounce a search input in React?')

    const paragraphs = answer!.paragraphs
    await answer!.read('paragraphs').should.have.length(2)
    await answer!
      .textOf(paragraphs[0]!)
      .should.equal(
        'Wrap the value in a useDebounce hook. It returns the latest value once it stops changing for delay milliseconds.',
      )
    // inline code
    await answer!.read('codeIn', paragraphs[0]!).should.eql(['useDebounce', 'delay'])
    await answer!
      .textOf(paragraphs[1]!)
      .should.equal('Pass the debounced value to your fetch instead of the raw input.')

    const block = answer!.find(CodeBlockHarness)
    // the fence names its language
    await block.read('title').should.equal('tsx')
    await block.read('lines').should.have.length(10)
    await the(
      block.code.startsWith('export function useDebounce<T>(value: T, delay = 300) {'),
    ).should.be.true()
    // the closing fence has arrived
    await block.read('canCopy').should.be.true()
    await a11yAudit()

    const replayButton = () => ButtonHarness.findAll().find(button => button.label === 'Replay')
    await replayButton()!.click()
    const [, again] = MessageHarness.findAll()
    // streamed in again
    await again!.find(CodeBlockHarness).read('lines').should.have.length(10)
    // Replay shows once the reply is done
    await the(Boolean(replayButton())).should.be.true()
    await a11yAudit()
  })
})

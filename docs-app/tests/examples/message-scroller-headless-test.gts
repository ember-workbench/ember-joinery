import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MessageScrollerHarness } from '@ember-joinery/test-support'
import { chatTiming } from 'docs-app/examples/chat/scripted-chat'
import MessageScrollerHeadless from 'docs-app/examples/message-scroller-headless'
import { Example } from 'docs-app/tests/helpers/harnesses/examples/message-scroller-headless'

module('Example | message-scroller-headless', function (hooks) {
  setupRenderingTest(hooks)
  // The reply streams in at once, with no delay between its words.
  hooks.beforeEach(() => void (chatTiming.scale = 0))
  hooks.afterEach(() => void (chatTiming.scale = 1))

  test('the headless parts, with markup and styles of your own', async function () {
    await render(<template><MessageScrollerHeadless /></template>)
    const chat = new MessageScrollerHarness()
    await chat.settle()
    // no styled frame
    await chat.attributeOf('element', 'data-slot').should.be.null()
    await chat.read('messageIds').should.have.length(2)
    await chat.textOf(chat.button()).should.equal('Jump to latest')
    await chat.attributeOf(chat.button(), 'inert').should.not.be.null()
    const example = new Example()
    await example.locate(example.send).click()
    await chat.settle()
    // a turn and its streamed reply
    await chat.read('messageIds').should.have.length(4)
    // the script has run out
    await example.attributeOf('send', 'disabled').should.not.be.null()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  DropdownMenuHarness,
  EmptyHarness,
  MessageHarness,
  MessageScrollerHarness,
  the,
} from '@ember-joinery/test-support'
import { chatTiming } from 'docs-app/examples/chat/scripted-chat'
import MessageScrollerDemo from 'docs-app/examples/message-scroller-demo'
import { Composer } from 'docs-app/tests/helpers/harnesses/examples/message-scroller-demo'

/** Two positions within a pixel: the test container's scale rounds a scroll to its pixels. */
const near = (actual: number, expected: number) => Math.abs(actual - expected) <= 1

/** The button with this accessible name. */
const button = (label: string) => ButtonHarness.findAll().find(button => button.label === label)!

/**
 * The composer's menu. Its trigger, the "Add files" button, sits inside the InputGroup (the
 * menu goes around the whole group, so the group keeps its block-end addon as a child), which
 * makes the button the group's in the component tree: this page object points the menu's
 * harness at it.
 */
class ComposerMenu extends DropdownMenuHarness {
  override get trigger(): HTMLElement {
    return button('Add files').element
  }
}

module('Example | message-scroller-demo', function (hooks) {
  setupRenderingTest(hooks)
  // The reply streams in at once, with no delay between its words.
  hooks.beforeEach(() => void (chatTiming.scale = 0))
  hooks.afterEach(() => void (chatTiming.scale = 1))

  test('a new chat: send streams a scripted reply, and the next turn settles near the top', async function () {
    await render(<template><MessageScrollerDemo /></template>)
    // the composer lays its buttons out below its text
    const composer = new Composer()
    await composer.read('stacks').should.be.true()
    // it opens empty
    await new EmptyHarness().read('exists').should.be.true()
    await composer.textOf('nextMessage').should.include("I'm building a chat for our app")

    await button('Send').click()
    const chat = new MessageScrollerHarness()
    await chat.settle()
    const [question, answer] = MessageHarness.findAll()
    await question!.read('align').should.equal('end')
    await answer!.read('align').should.equal('start')
    // the whole reply streamed in
    await answer!.bubbles[0]!.read('text').should.match(
      /^That's the classic streaming scroll problem\./,
    )
    // the user's turn is the anchor
    await chat.read('anchorIds').should.eql([chat.messageIds[0]!])
    // done streaming
    await chat.attributeOf('content', 'aria-busy').should.equal('false')

    await button('Send').click()
    await chat.settle()
    const turn = chat.anchorIds[1]!
    const padding = parseFloat(await chat.styleOf('content', 'padding-top'))
    // the new turn, with the previous reply peeking above it
    await the(near(chat.itemTop(turn), padding + 64)).should.be.true()

    const menu = new ComposerMenu()
    await menu.open()
    await menu
      .read('items')
      .should.eql(['Add Photos & Files', 'Create Image', 'Deep Research', 'Web Search'])
    await menu.close()

    await button('Reset conversation').click()
    // Reset clears the conversation
    await new EmptyHarness().read('exists').should.be.true()
    await a11yAudit()
  })
})

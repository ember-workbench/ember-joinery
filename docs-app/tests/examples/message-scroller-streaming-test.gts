import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  EmptyHarness,
  InputGroupHarness,
  MessageHarness,
  MessageScrollerHarness,
  the,
} from '@ember-joinery/test-support'
import { chatTiming } from 'docs-app/examples/chat/scripted-chat'
import MessageScrollerStreaming from 'docs-app/examples/message-scroller-streaming'

/** The button with this accessible name. */
const button = (label: string) => ButtonHarness.findAll().find(button => button.label === label)!

/** The composer, with a check on how it lays out its addon. */
class Composer extends InputGroupHarness {
  /**
   * Whether the composer stacks its block-end addon below its 56px text (a column, as upstream's
   * does), rather than squeezing both into one row.
   */
  get stacks(): boolean {
    const addon = this.addon('block-end')
    return (
      getComputedStyle(this.element).flexDirection === 'column' &&
      this.element.offsetHeight >= 56 + addon.offsetHeight
    )
  }
}

module('Example | message-scroller-streaming', function (hooks) {
  setupRenderingTest(hooks)
  // The reply streams in at once, with no delay between its words.
  hooks.beforeEach(() => void (chatTiming.scale = 0))
  hooks.afterEach(() => void (chatTiming.scale = 1))

  test('autoScroll follows the reply at the live edge, and leaves a reader who scrolled up alone', async function () {
    await render(<template><MessageScrollerStreaming /></template>)
    // the composer lays its buttons out below its text
    await new Composer().read('stacks').should.be.true()
    await new EmptyHarness().read('exists').should.be.true()
    // nothing to reset yet
    await button('Reset stream').read('isDisabled').should.be.true()

    await button('Send').click()
    const chat = new MessageScrollerHarness()
    await chat.settle()
    await the(MessageHarness.findAll()).should.have.length(2)
    await button('Send').click()
    await chat.settle()
    await button('Send').click()
    await chat.settle()
    // it followed the streamed replies
    await chat.read('isAtEnd').should.be.true()
    // no "jump to latest" while it follows
    await chat.read('isButtonActive').should.be.false()

    await chat.scrollBy(-300)
    // scrolled up: the button appears
    await chat.read('isButtonActive').should.be.true()
    await chat.read('canScrollToEnd').should.be.true()
    await chat.clickButton()
    // the button brings them back
    await chat.read('isAtEnd').should.be.true()
    await button('Send').click()
    await chat.settle()
    await the(MessageHarness.findAll()).should.have.length(8)
    // the script has run out
    await button('Send').read('isDisabled').should.be.true()
    await button('Reset stream').click()
    await new EmptyHarness().read('exists').should.be.true()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  InputGroupHarness,
  MessageScrollerHarness,
  SliderHarness,
  the,
} from '@ember-joinery/test-support'
import { chatTiming } from 'docs-app/examples/chat/scripted-chat'
import MessageScrollerPreviousContext from 'docs-app/examples/message-scroller-previous-context'

/** Two positions within a pixel: the test container's scale rounds a scroll to its pixels. */
const near = (actual: number, expected: number) => Math.abs(actual - expected) <= 1

/** The button with this accessible name. */
const button = (label: string) => ButtonHarness.findAll().find(button => button.label === label)!

/** The composer: an input group with an addon at its block end. */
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

/** The peek slider, with the element around it that shows its value. */
class Peek extends SliderHarness {
  get container(): HTMLElement | null {
    return this.element.parentElement
  }
}

module('Example | message-scroller-previous-context', function (hooks) {
  setupRenderingTest(hooks)
  // The reply streams in at once, with no delay between its words.
  hooks.beforeEach(() => void (chatTiming.scale = 0))
  hooks.afterEach(() => void (chatTiming.scale = 1))

  test('the slider sets how much of the previous reply peeks above a new turn', async function () {
    await render(<template><MessageScrollerPreviousContext /></template>)
    // the composer lays its buttons out below its text
    await new Composer().read('stacks').should.be.true()
    const chat = new MessageScrollerHarness()
    await chat.settle()
    // it opens on the first exchange
    await chat.read('messageIds').should.have.length(2)
    const peek = new Peek()
    await peek.read('value').should.eql([64])
    await the([peek.min, peek.max]).should.eql([64, 128])

    const padding = parseFloat(await chat.styleOf('content', 'padding-top'))
    await button('Send').click()
    await chat.settle()
    const [, second] = chat.anchorIds
    // scrollMargin 24, plus the 64px peek.
    await the(near(chat.itemTop(second!), padding + 24 + 64)).should.be.true()

    await peek.press('End')
    await peek.read('value').should.eql([128])
    await peek.textOf('container').should.include('128px')
    await button('Send').click()
    await chat.settle()
    const third = chat.anchorIds[2]!
    await the(near(chat.itemTop(third), padding + 24 + 128)).should.be.true()

    await button('Reset context example').click()
    await chat.settle()
    await chat.read('messageIds').should.have.length(2)
    // the peek goes back too
    await new SliderHarness().read('value').should.eql([64])
    await a11yAudit()
  })
})

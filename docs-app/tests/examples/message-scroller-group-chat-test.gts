import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  MarkerHarness,
  MessageHarness,
  MessageScrollerHarness,
  the,
} from '@ember-joinery/test-support'
import MessageScrollerGroupChat from 'docs-app/examples/message-scroller-group-chat'

/** Two positions within a pixel: the test container's scale rounds a scroll to its pixels. */
const near = (actual: number, expected: number) => Math.abs(actual - expected) <= 1

/** The button with this accessible name. */
const button = (label: string) => ButtonHarness.findAll().find(button => button.label === label)!

/** The chat, with the height of its viewport as the layout gives it. */
class Chat extends MessageScrollerHarness {
  get viewportHeight(): number {
    return this.viewport.offsetHeight
  }
}

module('Example | message-scroller-group-chat', function (hooks) {
  setupRenderingTest(hooks)

  test('a join marker anchors the next turn, then the reply comes in below it', async function () {
    await render(<template><MessageScrollerGroupChat /></template>)
    const chat = new Chat()
    await chat.settle()
    await chat.read('messageIds').should.eql(['group-1', 'group-2', 'group-3'])
    const messages = MessageHarness.findAll()
    // others' messages carry their name
    await the(messages.map(message => [message.align, message.headerText])).should.eql([
      ['end', ''],
      ['start', 'Mary (Agent)'],
      ['end', ''],
    ])
    await the(messages.map(message => message.bubbles[0]!.variant)).should.eql([
      'muted',
      'ghost',
      'muted',
    ])

    await button('Add Rocky').click()
    await chat.settle()
    const marker = new MarkerHarness()
    await marker.read('text').should.equal('Rocky has joined the chat')
    const row = chat.items.at(-1)!
    await chat.attributeOf(row, 'data-scroll-anchor').should.equal('true')
    await chat.attributeOf(row, 'data-message-id').should.be.null()
    const padding = parseFloat(await chat.styleOf('content', 'padding-top'))
    const viewport = await chat.boxOf('viewport')
    const top =
      ((await chat.boxOf(row)).top - viewport.top) / (viewport.height / chat.viewportHeight)
    // the marker settles near the top
    await the(near(top, padding + 64)).should.be.true()

    await button('Send Message as Rocky').click()
    await chat.settle()
    const rocky = MessageHarness.findAll().at(-1)!
    await rocky.read('headerText').should.equal('Rocky')
    await rocky.bubbles[0]!.read('variant').should.equal('tinted')
    await button('Send Message as Rocky').read('isDisabled').should.be.true()

    await button('Reset conversation').click()
    await chat.settle()
    await chat.read('messageIds').should.eql(['group-1', 'group-2', 'group-3'])
    await a11yAudit()
  })
})

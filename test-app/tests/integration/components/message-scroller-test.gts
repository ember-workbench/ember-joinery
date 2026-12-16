import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { fn } from '@ember/helper'
import { htmlSafe } from '@ember/template'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  MessageScrollerConsumer,
  MessageScrollerProvider as HeadlessProvider,
  messageScrollerButton,
  type MessageScrollerDefaultScrollPosition,
  type MessageScrollerScrollAlign,
  type MessageScrollerScrollOptions,
} from '@ember-joinery/primitives/message-scroller'
import { Button, MessageScrollerItem, MessageScrollerProvider } from '@ember-joinery/ember'
import { ButtonHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { MessageScrollerHarness } from 'test-app/tests/helpers/harnesses/components/message-scroller'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** The commands the provider yields. */
interface Commands {
  scrollToMessage: (messageId: string, options?: MessageScrollerScrollOptions) => boolean
}

/** A transcript row: a fixed height, so the geometry is exact. */
class Row {
  @tracked height: number
  constructor(
    readonly id: string,
    height: number,
    readonly anchor = false,
  ) {
    this.height = height
  }
  get style() {
    return htmlSafe(`height: ${this.height}px`)
  }
}

/** The rows, and the provider's arguments, for a test to change. */
class Transcript {
  @tracked rows: Row[]
  @tracked autoScroll = false
  @tracked defaultScrollPosition: MessageScrollerDefaultScrollPosition | undefined
  @tracked peek: number | undefined
  constructor(rows: Row[] = []) {
    this.rows = rows
  }
  append(...rows: Row[]) {
    this.rows = [...this.rows, ...rows]
  }
  prepend(...rows: Row[]) {
    this.rows = [...rows, ...this.rows]
  }
  row(id: string) {
    return this.rows.find(row => row.id === id)!
  }
}

/** Whether a click listener of the test's prevents the button's scroll. */
class Switch {
  @tracked stop = true
}

const join = (ids: string[]) => ids.join(',')
const jump = (scroller: Commands, messageId: string) => void scroller.scrollToMessage(messageId)

/** A user's turn (an anchor) and the reply after it. */
const turn = (n: number, reply: number) => [new Row(`u${n}`, 60, true), new Row(`a${n}`, reply)]

// The rows are 24px apart in Nova (gap-6), in a 300px viewport.
const GAP = 24
const PEEK = 64

function renderTranscript(transcript: Transcript) {
  return render(
    <template>
      <div style="height: 300px; width: 320px">
        <MessageScrollerProvider
          @autoScroll={{transcript.autoScroll}}
          @defaultScrollPosition={{transcript.defaultScrollPosition}}
          @scrollPreviousItemPeek={{transcript.peek}}
          as |s|
        >
          <s.Root @name="chat">
            <s.Viewport>
              <s.Content>
                {{#each transcript.rows key="id" as |row|}}
                  <s.Item @messageId={{row.id}} @scrollAnchor={{row.anchor}} style={{row.style}}>
                    {{row.id}}
                  </s.Item>
                {{/each}}
              </s.Content>
            </s.Viewport>
            <s.Button />
          </s.Root>
        </MessageScrollerProvider>
      </div>
    </template>,
  )
}

module('Integration | components | message-scroller', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and attributes on every part, and the style sheet styles them', async function () {
    await renderTranscript(new Transcript([...turn(1, 100)]))
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await chat.classesOf().should.include('jn-message-scroller')
    await chat.classesOf().should.include('group/message-scroller')
    await chat.attributeOf('element', 'data-slot').should.equal('message-scroller')
    await chat.classesOf('viewport').should.include('jn-message-scroller-viewport')
    await chat.attributeOf('viewport', 'data-slot').should.equal('message-scroller-viewport')
    await chat.attributeOf('viewport', 'role').should.equal('region')
    await chat.attributeOf('viewport', 'aria-label').should.equal('Messages')
    await chat.attributeOf('viewport', 'tabindex').should.equal('0')
    await chat.classesOf('content').should.include('jn-message-scroller-content')
    await chat.attributeOf('content', 'data-slot').should.equal('message-scroller-content')
    await chat.attributeOf('content', 'role').should.equal('log')
    await chat.attributeOf('content', 'aria-relevant').should.equal('additions')
    await chat.attributeOf('spacer', 'aria-hidden').should.equal('true')
    await chat.attributeOf('spacer', 'hidden').should.not.be.null()
    await chat.classesOf(chat.item('u1')).should.include('jn-message-scroller-item')
    await chat.attributeOf(chat.item('u1'), 'data-slot').should.equal('message-scroller-item')
    await chat.attributeOf(chat.item('u1'), 'data-message-id').should.equal('u1')
    await chat.attributeOf(chat.item('u1'), 'data-scroll-anchor').should.equal('true')
    await chat.attributeOf(chat.item('a1'), 'data-scroll-anchor').should.equal('false')
    await chat.read('messageIds').should.eql(['u1', 'a1'])
    await chat.read('anchorIds').should.eql(['u1'])
    await chat.read('label').should.equal('Messages')

    const button = new ButtonHarness({ within: chat })
    await button.classesOf().should.include('jn-message-scroller-button')
    await button.attributeOf('element', 'data-slot').should.equal('message-scroller-button')
    await button.attributeOf('element', 'data-direction').should.equal('end')
    await button.attributeOf('element', 'type').should.equal('button')
    // upstream's default
    await button.read('variant').should.equal('secondary')
    await button.read('size').should.equal('icon-sm')
    await button.read('label').should.equal('Scroll to end')

    await chat.styleOf('element', 'display').should.equal('flex')
    await chat.styleOf('element', 'flex-direction').should.equal('column')
    await chat.styleOf('element', 'overflow').should.equal('hidden')
    await chat.styleOf('element', 'position').should.equal('relative')
    // size-full: it fills its parent
    await chat.styleOf('element', 'height').should.equal('300px')
    await chat.styleOf('viewport', 'overflow-y').should.equal('auto')
    await chat.styleOf('viewport', 'overscroll-behavior-y').should.equal('contain')
    await chat.styleOf('viewport', 'scrollbar-width').should.equal('thin')
    await chat.styleOf('viewport', 'scrollbar-gutter').should.equal('stable')
    await chat.styleOf('content', 'display').should.equal('flex')
    // Nova's gap-6
    await chat.styleOf('content', 'row-gap').should.equal(`${GAP}px`)
    const item = chat.item('u1')
    // a row far out of view skips its rendering
    await chat.styleOf(item, 'content-visibility').should.equal('auto')
    await chat.styleOf(item, 'flex-shrink').should.equal('0')
    await a11yAudit()
  })

  test('a saved transcript opens at the end, hidden until it gets there', async function () {
    const transcript = new Transcript([...turn(1, 200), ...turn(2, 400)])
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    // the default, end
    await chat.read('isAtEnd').should.be.true()
    // shown once it is there
    await chat.read('isPendingScroll').should.be.false()
    await chat.read('canScrollToStart').should.be.true()
    await chat.read('canScrollToEnd').should.be.false()
    // nothing below: the button is out of the way
    await chat.read('isButtonActive').should.be.false()
    await chat.attributeOf(chat.button(), 'inert').should.not.be.null()
    await chat.attributeOf(chat.button(), 'tabindex').should.equal('-1')
    // and faded out
    await chat.styleOf(chat.button(), 'pointer-events').should.equal('none')
    await a11yAudit()
  })

  test('@defaultScrollPosition="start" opens at the top, with nothing to hide', async function () {
    const transcript = new Transcript([...turn(1, 200), ...turn(2, 400)])
    transcript.defaultScrollPosition = 'start'
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    // start needs no hold
    await chat.read('isPendingScroll').should.be.false()
    await chat.settle()
    await chat.read('isAtStart').should.be.true()
    await chat.read('canScrollToEnd').should.be.true()
    await chat.read('isButtonActive').should.be.true()
    await chat.attributeOf(chat.button(), 'inert').should.be.null()
    await chat.attributeOf(chat.button(), 'tabindex').should.be.null()
    await a11yAudit()
  })

  test('@defaultScrollPosition="last-anchor" opens at the last turn, with the previous one peeking', async function () {
    const transcript = new Transcript([...turn(1, 200), ...turn(2, 400)])
    transcript.defaultScrollPosition = 'last-anchor'
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    // the last turn, 64px down
    await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
    // the previous reply peeks above it
    await chat.read('isItemVisible', 'a1').should.be.true()
    await chat.read('isAtEnd').should.be.false()
    await chat.read('canScrollToEnd').should.be.true()
    await a11yAudit()
  })

  test('"last-anchor" opens at the end when the last turn fits', async function () {
    const transcript = new Transcript([...turn(1, 400), ...turn(2, 100)])
    transcript.defaultScrollPosition = 'last-anchor'
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    // the last turn fits: it opens at the end
    await chat.read('isAtEnd').should.be.true()
    await chat.read('isPendingScroll').should.be.false()
    await a11yAudit()
  })

  test('"last-anchor" opens at the end when there is no anchor', async function () {
    const transcript = new Transcript([new Row('m1', 400), new Row('m2', 400), new Row('m3', 400)])
    transcript.defaultScrollPosition = 'last-anchor'
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    // no row is an anchor
    await chat.read('anchorIds').should.eql([])
    // and there is somewhere to scroll
    await the(chat.maxScrollTop > 0).should.be.true()
    // so it opens at the end
    await chat.read('isAtEnd').should.be.true()
    // shown once it is there
    await chat.read('isPendingScroll').should.be.false()
    await a11yAudit()
  })

  test('"last-anchor" applies once the first rows arrive, when they come after the render', async function () {
    const transcript = new Transcript()
    transcript.defaultScrollPosition = 'last-anchor'
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    // an empty transcript is shown at once
    await chat.read('isPendingScroll').should.be.false()
    transcript.rows = [...turn(1, 200), ...turn(2, 400)]
    await chat.settle()
    // the last turn, 64px down
    await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
    await a11yAudit()
  })

  test('an empty transcript is shown at once', async function () {
    await renderTranscript(new Transcript())
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await chat.read('isPendingScroll').should.be.false()
    await chat.read('scrollable').should.eql({ start: false, end: false })
    await chat.read('isButtonActive').should.be.false()
    await a11yAudit()
  })

  test('the button scrolls to the end, and steps out of the way', async function () {
    const transcript = new Transcript([...turn(1, 200), ...turn(2, 400)])
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await chat.scrollTo(0)
    // more below
    await chat.read('canScrollToEnd').should.be.true()
    await chat.read('isButtonActive').should.be.true()
    const button = new ButtonHarness({ within: chat })
    await button.focus()
    await chat.clickButton()
    // it scrolled to the end
    await chat.read('isAtEnd').should.be.true()
    // it gave up focus, as it goes inert
    await button.read('isFocused').should.be.false()
    await chat.read('isButtonActive').should.be.false()
    await chat.read('canScrollToEnd').should.be.false()
    await a11yAudit()
  })

  test('it reads the flex gap only when an anchored turn needs the spacer', async function () {
    const transcript = new Transcript([...turn(1, 400)])
    transcript.defaultScrollPosition = 'end'
    const chat = new MessageScrollerHarness('chat')
    const getComputedStyle = window.getComputedStyle
    let gapReads = 0

    window.getComputedStyle = (element, pseudo) => {
      const style = getComputedStyle.call(window, element, pseudo)
      if (!element.classList.contains('jn-message-scroller-content')) return style
      return new Proxy(style, {
        get(target, property) {
          if (property === 'rowGap') gapReads++
          const value = Reflect.get(target, property, target)
          return typeof value === 'function' ? value.bind(target) : value
        },
      })
    }

    try {
      await renderTranscript(transcript)
      await chat.settle()
      await the(gapReads).should.equal(0)
      await the(chat.spacer.hidden).should.be.true()
      await chat.read('isAtEnd').should.be.true()

      transcript.append(new Row('u2', 60, true))
      await chat.settle()
      await the(gapReads).should.be.above(0)
      await the(chat.spacer.hidden).should.be.false()
      await the(chat.spacer.style.marginTop).should.equal(`-${GAP}px`)
      await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
    } finally {
      window.getComputedStyle = getComputedStyle
    }
    await a11yAudit()
  })

  test('a new anchored turn settles near the top, with room below it for the reply', async function () {
    const transcript = new Transcript([...turn(1, 400)])
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await chat.read('isAtEnd').should.be.true()

    transcript.append(new Row('u2', 60, true))
    await chat.settle()
    // the new turn, 64px down
    await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
    // with the previous reply peeking above
    await chat.read('isItemVisible', 'a1').should.be.true()
    const spacer = chat.spacer
    // a spacer makes the room
    await the(spacer.hidden).should.be.false()

    transcript.append(new Row('a2', 100))
    await chat.settle()
    // the reply arriving moves nothing
    await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)

    transcript.row('a2').height = 600
    await chat.settle()
    // nor does it growing past the edge
    await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
    // the reply took up the room
    await the(spacer.hidden).should.be.true()
    await chat.read('canScrollToEnd').should.be.true()
    await a11yAudit()
  })

  test('@scrollPreviousItemPeek sets how much of the previous turn stays in view', async function () {
    const transcript = new Transcript([...turn(1, 400)])
    transcript.peek = 120
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    transcript.append(new Row('u2', 60, true))
    await chat.settle()
    await the(Math.round(chat.itemTop('u2'))).should.equal(120)
    await a11yAudit()
  })

  test('@autoScroll follows a streamed reply at the end, until the reader scrolls away', async function () {
    const transcript = new Transcript([new Row('u1', 60, true), new Row('a1', 100)])
    transcript.autoScroll = true
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()

    transcript.row('a1').height = 500
    await chat.settle()
    // it follows the reply as it grows
    await chat.read('isAtEnd').should.be.true()
    // and says there is nothing below while it follows
    await chat.read('canScrollToEnd').should.be.false()

    await chat.scrollBy(-120)
    const top = chat.scrollTop
    transcript.row('a1').height = 700
    await chat.settle()
    // scrolled away: the stream leaves the reader alone
    await chat.read('scrollTop').should.equal(top)
    await chat.read('canScrollToEnd').should.be.true()
    await chat.read('isButtonActive').should.be.true()

    await chat.clickButton()
    await chat.read('isAtEnd').should.be.true()
    transcript.row('a1').height = 900
    await chat.settle()
    // the button follows the end again
    await chat.read('isAtEnd').should.be.true()
    await a11yAudit()
  })

  test('@autoScroll: a scroll key releases following too', async function () {
    const transcript = new Transcript([new Row('u1', 60, true), new Row('a1', 500)])
    transcript.autoScroll = true
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await chat.read('isAtEnd').should.be.true()
    await chat.focus()
    await chat.pressKey('PageUp')
    const top = chat.scrollTop
    // PageUp scrolled up
    await the(top < chat.maxScrollTop).should.be.true()
    transcript.row('a1').height = 800
    await chat.settle()
    // and the stream left it there
    await chat.read('scrollTop').should.equal(top)
    await chat.pressKey('End')
    await chat.read('isAtEnd').should.be.true()
    await a11yAudit()
  })

  test('@autoScroll with an anchored turn: it holds the turn, then follows once the reply fills the view', async function () {
    const transcript = new Transcript([...turn(1, 400)])
    transcript.autoScroll = true
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    transcript.append(new Row('u2', 60, true), new Row('a2', 20))
    await chat.settle()
    // the new turn is held near the top
    await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
    transcript.row('a2').height = 100
    await chat.settle()
    // still held as the reply streams
    await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
    transcript.row('a2').height = 700
    await chat.settle()
    // the reply filled the view: it follows the end
    await chat.read('isAtEnd').should.be.true()
    transcript.row('a2').height = 900
    await chat.settle()
    await chat.read('isAtEnd').should.be.true()
    await a11yAudit()
  })

  test('history prepended above keeps the reader on the row they were reading', async function () {
    const transcript = new Transcript([...turn(3, 200), ...turn(4, 300)])
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await chat.scrollTo(150)
    const [first] = chat.visibleIds
    const before = chat.itemTop(first!)
    transcript.prepend(...turn(1, 300), ...turn(2, 300))
    await chat.settle()
    await the(chat.messageIds.slice(0, 2)).should.eql(['u1', 'a1'])
    // the first row in view stayed where it was
    await the(Math.abs(chat.itemTop(first!) - before)).should.not.be.above(1)
    await a11yAudit()
  })

  test('scrollToMessage lines a row up, and the commands say whether they could', async function () {
    const transcript = new Transcript([...turn(1, 300), ...turn(2, 300), ...turn(3, 300)])
    let jump: (id: string, align?: MessageScrollerScrollAlign, margin?: number) => boolean
    const capture = (s: Commands) => {
      jump = (id, align = 'start', scrollMargin) => s.scrollToMessage(id, { align, scrollMargin })
    }
    await render(
      <template>
        <div style="height: 300px; width: 320px">
          <MessageScrollerProvider as |s|>
            {{capture s}}
            <s.Root @name="chat">
              <s.Viewport>
                <s.Content>
                  {{#each transcript.rows key="id" as |row|}}
                    <s.Item @messageId={{row.id}} @scrollAnchor={{row.anchor}} style={{row.style}}>
                      {{row.id}}
                    </s.Item>
                  {{/each}}
                </s.Content>
              </s.Viewport>
            </s.Root>
          </MessageScrollerProvider>
        </div>
      </template>,
    )
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await the(jump!('u2')).should.be.true()
    await chat.settle()
    // align start
    await the(Math.round(chat.itemTop('u2'))).should.equal(0)
    jump!('u2', 'start', 24)
    await chat.settle()
    // with a margin
    await the(Math.round(chat.itemTop('u2'))).should.equal(24)
    jump!('u2', 'center')
    await chat.settle()
    // align center
    await the(Math.round(chat.itemTop('u2'))).should.equal((300 - 60) / 2)
    jump!('a2', 'end')
    await chat.settle()
    // align end: its bottom at the bottom
    await the(Math.round(chat.itemTop('a2'))).should.equal(0)
    jump!('a2', 'nearest')
    await chat.settle()
    // nearest: in view, it stays put
    await the(Math.round(chat.itemTop('a2'))).should.equal(0)
    // a row that is not there
    await the(jump!('missing')).should.be.false()
    await a11yAudit()
  })

  test('scrollToMessage before any row has rendered waits for it', async function () {
    const transcript = new Transcript()
    let api: Commands | undefined
    const capture = (s: Commands) => void (api = s)
    await render(
      <template>
        <div style="height: 300px; width: 320px">
          <MessageScrollerProvider as |s|>
            {{capture s}}
            <s.Root @name="chat">
              <s.Viewport>
                <s.Content>
                  {{#each transcript.rows key="id" as |row|}}
                    <s.Item @messageId={{row.id}} @scrollAnchor={{row.anchor}} style={{row.style}}>
                      {{row.id}}
                    </s.Item>
                  {{/each}}
                </s.Content>
              </s.Viewport>
            </s.Root>
          </MessageScrollerProvider>
        </div>
      </template>,
    )
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    // queued
    await the(api!.scrollToMessage('u2')).should.be.true()
    transcript.rows = [...turn(1, 300), ...turn(2, 300), ...turn(3, 300)]
    await chat.settle()
    // the permalink landed once the row came
    await the(Math.round(chat.itemTop('u2'))).should.equal(0)
    await a11yAudit()
  })

  test('the provider yields the scroll state, and Visibility tracks where the reader is', async function () {
    const transcript = new Transcript([...turn(1, 300), ...turn(2, 300), ...turn(3, 300)])
    await render(
      <template>
        <div style="height: 300px; width: 320px">
          <MessageScrollerProvider @defaultScrollPosition="start" as |s|>
            <p data-test-state>{{if s.scrollable.start "up"}} {{if s.scrollable.end "down"}}</p>
            <s.Visibility as |v|>
              <p data-test-current>{{v.currentAnchorId}}</p>
              <p data-test-visible>{{join v.visibleMessageIds}}</p>
            </s.Visibility>
            <s.Root @name="chat">
              <s.Viewport>
                <s.Content>
                  {{#each transcript.rows key="id" as |row|}}
                    <s.Item @messageId={{row.id}} @scrollAnchor={{row.anchor}} style={{row.style}}>
                      {{row.id}}
                    </s.Item>
                  {{/each}}
                </s.Content>
              </s.Viewport>
            </s.Root>
          </MessageScrollerProvider>
        </div>
      </template>,
    )
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await fixture('state').textOf().should.equal('down')
    await fixture('current').textOf().should.equal('u1')
    await fixture('visible').textOf().should.equal('u1,a1')
    await chat.scrollTo(chat.item('u2').offsetTop - PEEK)
    await fixture('state').textOf().should.equal('up down')
    // the turn at the reading line
    await fixture('current').textOf().should.equal('u2')
    await chat.scrollTo(chat.maxScrollTop)
    await fixture('state').textOf().should.equal('up')
    await fixture('current').textOf().should.equal('u3')
    await a11yAudit()
  })

  test('the viewport is in the tab order, and the button joins it only when it has somewhere to go', async function () {
    const transcript = new Transcript([...turn(1, 200), ...turn(2, 400)])
    await renderTranscript(transcript)
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await tab()
    // the viewport takes focus, so a keyboard can scroll it
    await chat.isFocusedAt('viewport').should.be.true()
    await tab()
    // an inactive button is no stop
    await chat.isFocusedAt(chat.button()).should.be.false()
    await chat.scrollTo(0)
    await chat.focus()
    await tab()
    // active, it is one
    await chat.isFocusedAt(chat.button()).should.be.true()
    await a11yAudit()
  })

  test('@direction="start": the button scrolls to the top, and its arrow points up', async function () {
    const transcript = new Transcript([...turn(1, 200), ...turn(2, 400)])
    await render(
      <template>
        <div style="height: 300px; width: 320px">
          <MessageScrollerProvider as |s|>
            <s.Root @name="chat">
              <s.Viewport>
                <s.Content>
                  {{#each transcript.rows key="id" as |row|}}
                    <s.Item @messageId={{row.id}} style={{row.style}}>{{row.id}}</s.Item>
                  {{/each}}
                </s.Content>
              </s.Viewport>
              <s.Button @direction="start" />
            </s.Root>
          </MessageScrollerProvider>
        </div>
      </template>,
    )
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    const button = new ButtonHarness({ within: chat })
    await button.read('label').should.equal('Scroll to start')
    await chat.attributeOf(chat.button('start'), 'data-direction').should.equal('start')
    await chat.read('isButtonActive', 'start').should.be.true()
    const rotate = await chat.styleOf(chat.icon('start'), 'rotate')
    const turned = rotate === 'none' ? await chat.styleOf(chat.icon('start'), 'transform') : rotate
    // rotate-180
    await the(turned).should.not.equal('none')
    await chat.clickButton('start')
    await chat.read('isAtStart').should.be.true()
    await chat.read('isButtonActive', 'start').should.be.false()
    await a11yAudit()
  })

  test('RTL: the button stays in the middle', async function () {
    const transcript = new Transcript([...turn(1, 200), ...turn(2, 400)])
    transcript.defaultScrollPosition = 'start'
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="height: 300px; width: 320px">
            <MessageScrollerProvider @defaultScrollPosition="start" as |s|>
              <s.Root @name="chat">
                <s.Viewport @label="الرسائل">
                  <s.Content>
                    {{#each transcript.rows key="id" as |row|}}
                      <s.Item @messageId={{row.id}} style={{row.style}}>{{row.id}}</s.Item>
                    {{/each}}
                  </s.Content>
                </s.Viewport>
                <s.Button @label="انتقل إلى الأحدث" />
              </s.Root>
            </MessageScrollerProvider>
          </div>
        </DirectionProvider>
      </template>,
    )
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await chat.read('label').should.equal('الرسائل')
    const frame = await chat.boxOf()
    const button = await chat.boxOf(chat.button())
    const middle = (box: DOMRect) => box.left + box.width / 2
    // centred, right to left too
    await the(Math.abs(middle(button) - middle(frame))).should.be.below(1)
    await new ButtonHarness({ within: chat }).read('label').should.equal('انتقل إلى الأحدث')
    await a11yAudit()
  })

  test('the parts on their own find the provider, and the headless ones are unstyled', async function () {
    const transcript = new Transcript([...turn(1, 200), ...turn(2, 400)])
    await render(
      <template>
        <div style="height: 300px; width: 320px">
          <HeadlessProvider @defaultScrollPosition="start" as |s|>
            <s.Root @name="chat" style="position: relative; height: 100%; overflow: hidden">
              <s.Viewport style="height: 100%; overflow-y: auto">
                <s.Content style="display: flex; flex-direction: column; gap: 24px">
                  {{#each transcript.rows key="id" as |row|}}
                    <MessageScrollerItem
                      @messageId={{row.id}}
                      @scrollAnchor={{row.anchor}}
                      style={{row.style}}
                    >{{row.id}}</MessageScrollerItem>
                  {{/each}}
                </s.Content>
              </s.Viewport>
              <s.Button />
              <MessageScrollerConsumer as |api|>
                <Button
                  @name="own"
                  {{messageScrollerButton scroller=api.state behavior="auto"}}
                >Jump to latest</Button>
                <Button @name="jump" {{on "click" (fn jump api "u2")}}>
                  Jump to the second turn
                </Button>
              </MessageScrollerConsumer>
            </s.Root>
          </HeadlessProvider>
        </div>
      </template>,
    )
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await chat.classesOf().should.not.include('jn-message-scroller')
    await chat.attributeOf('element', 'data-slot').should.be.null()
    // the styled item, inside the headless provider
    await chat.classesOf(chat.item('u1')).should.include('jn-message-scroller-item')
    const [headless] = chat.parts('button')
    // the headless button shows its label
    await chat.textOf(headless!).should.equal('Scroll to end')
    const own = new ButtonHarness('own')
    await own.attributeOf('element', 'data-active').should.equal('true')
    await own.attributeOf('element', 'data-direction').should.equal('end')
    await own.attributeOf('element', 'data-test-jn-part').should.equal('button')
    await new ButtonHarness('jump').click()
    await chat.settle()
    await the(Math.round(chat.itemTop('u2'))).should.equal(0)
    await own.click()
    await chat.settle()
    // your own element as the button
    await chat.read('isAtEnd').should.be.true()
    await own.attributeOf('element', 'data-active').should.equal('false')
    await own.attributeOf('element', 'inert').should.not.be.null()
    await a11yAudit()
  })

  test('the button takes @as, keeps a tabindex of your own while active, and a click of yours can stop it', async function () {
    const transcript = new Transcript([...turn(1, 200), ...turn(2, 400)])
    transcript.defaultScrollPosition = 'start'
    const state = new Switch()
    const onClick = (event: MouseEvent) => {
      if (state.stop) event.preventDefault()
    }
    await render(
      <template>
        <div style="height: 300px; width: 320px">
          <MessageScrollerProvider @defaultScrollPosition="start" as |s|>
            <s.Root @name="chat">
              <s.Viewport>
                <s.Content>
                  {{#each transcript.rows key="id" as |row|}}
                    <s.Item @messageId={{row.id}} style={{row.style}}>{{row.id}}</s.Item>
                  {{/each}}
                </s.Content>
              </s.Viewport>
              <s.Button
                @as="div"
                @name="jump"
                @behavior="auto"
                role="button"
                tabindex="0"
                {{on "click" onClick}}
              />
            </s.Root>
          </MessageScrollerProvider>
        </div>
      </template>,
    )
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    const button = new ButtonHarness('jump')
    // @as
    await the(button.element.tagName).should.equal('DIV')
    await button.classesOf().should.include('jn-message-scroller-button')
    await chat.read('isButtonActive').should.be.true()
    // your own tabindex, while active
    await button.attributeOf('element', 'tabindex').should.equal('0')

    await chat.clickButton()
    // your listener called preventDefault(): no scroll
    await chat.read('isAtStart').should.be.true()
    await chat.read('isButtonActive').should.be.true()

    state.stop = false
    await chat.clickButton()
    // without it, the button scrolls
    await chat.read('isAtEnd').should.be.true()
    await chat.read('isButtonActive').should.be.false()
    await button.attributeOf('element', 'tabindex').should.equal('-1')
    await button.attributeOf('element', 'inert').should.not.be.null()

    await chat.scrollTo(0)
    await chat.read('isButtonActive').should.be.true()
    // and yours comes back
    await button.attributeOf('element', 'tabindex').should.equal('0')
    await a11yAudit()
  })

  test('the harness reads the button as inactive while it is inert or out of the tab order', async function () {
    const transcript = new Transcript([...turn(1, 200), ...turn(2, 400)])
    await render(
      <template>
        <div style="height: 300px; width: 320px">
          <MessageScrollerProvider @defaultScrollPosition="start" as |s|>
            <s.Root @name="chat">
              <s.Viewport>
                <s.Content>
                  {{#each transcript.rows key="id" as |row|}}
                    <s.Item @messageId={{row.id}} style={{row.style}}>{{row.id}}</s.Item>
                  {{/each}}
                </s.Content>
              </s.Viewport>
              <s.Button />
            </s.Root>
          </MessageScrollerProvider>
        </div>
      </template>,
    )
    const chat = new MessageScrollerHarness('chat')
    await chat.settle()
    await chat.read('isButtonActive').should.be.true()
    chat.element.setAttribute('inert', '')
    // inside something inert, it is out of reach
    await chat.read('isButtonActive').should.be.false()
    chat.element.removeAttribute('inert')
    chat.button().setAttribute('tabindex', '-1')
    // out of the tab order
    await chat.read('isButtonActive').should.be.false()
    chat.button().removeAttribute('tabindex')
    await chat.read('isButtonActive').should.be.true()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { htmlSafe } from '@ember/template'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  MessageScrollerProvider,
  type MessageScrollerApi,
  type MessageScrollerDefaultScrollPosition,
} from '@ember-joinery/primitives/message-scroller'
import { MessageScrollerHarness, the } from '@ember-joinery/test-support'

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

/** The rows and every argument of the provider and the viewport, for a test to change. */
class Transcript {
  @tracked rows: Row[]
  @tracked autoScroll: boolean | undefined
  @tracked defaultScrollPosition: MessageScrollerDefaultScrollPosition | undefined
  @tracked scrollEdgeThreshold: number | undefined
  @tracked scrollMargin: number | undefined
  @tracked preserveScrollOnPrepend: boolean | undefined
  /** Whether a `Visibility` is rendered, watching where the reader is. */
  @tracked watching = false
  /** The content's block padding, in pixels. */
  padding = 0
  /** What the provider yields, once it has rendered. */
  api: MessageScrollerApi | undefined
  constructor(rows: Row[] = []) {
    this.rows = rows
  }
  get contentStyle() {
    return htmlSafe(
      `display: flex; flex-direction: column; gap: ${GAP}px; padding: ${this.padding}px 0`,
    )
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
  /** What the provider yields. Throws before it has rendered. */
  get scroller(): MessageScrollerApi {
    if (!this.api) throw new Error('the provider has not rendered')
    return this.api
  }
}

const capture = (transcript: Transcript, api: MessageScrollerApi) => void (transcript.api = api)

/** A user's turn (an anchor) and the reply after it. */
const turn = (n: number, reply: number) => [new Row(`u${n}`, 60, true), new Row(`a${n}`, reply)]

/** Rows with no anchor among them. */
const plain = (...ids: string[]) => ids.map(id => new Row(id, 200))

const GAP = 24
const PEEK = 64
const EMPTY = { currentAnchorId: null, visibleMessageIds: [] }

/**
 * The headless parts, with no styles but what the test sets inline: a 300px viewport, its rows
 * 24px apart. The browser's own scroll anchoring is off (`overflow-anchor: none`), so the
 * tests see the scroller's.
 */
function renderTranscript(transcript: Transcript) {
  return render(
    <template>
      <div style="height: 300px; width: 320px">
        <MessageScrollerProvider
          @autoScroll={{transcript.autoScroll}}
          @defaultScrollPosition={{transcript.defaultScrollPosition}}
          @scrollEdgeThreshold={{transcript.scrollEdgeThreshold}}
          @scrollMargin={{transcript.scrollMargin}}
          as |s|
        >
          {{capture transcript s}}
          {{#if transcript.watching}}
            <s.Visibility />
          {{/if}}
          <s.Root @name="chat" style="position: relative; height: 100%; overflow: hidden">
            <s.Viewport
              @preserveScrollOnPrepend={{transcript.preserveScrollOnPrepend}}
              style="height: 100%; overflow-y: auto; overflow-anchor: none"
            >
              <s.Content style={{transcript.contentStyle}}>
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

module('Integration | primitives | message-scroller', function (hooks) {
  setupRenderingTest(hooks)

  module('the provider', function () {
    test('it renders no element of its own, and its parts carry ARIA and no styles', async function () {
      const transcript = new Transcript([...turn(1, 100)])
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      // the root is its child
      await the(chat.element.parentElement?.style.height).should.equal('300px')
      await chat.attributeOf('element', 'data-slot').should.be.null()
      // Before 7.1, Ember gives an element rendered through `As` `ember-view`; rendering() leaves
      // that out.
      // no classes
      await the(rendering(chat.element).classes).should.eql([])
      await chat.attributeOf('viewport', 'role').should.equal('region')
      await chat.attributeOf('viewport', 'aria-label').should.equal('Messages')
      await chat.attributeOf('viewport', 'tabindex').should.equal('0')
      await chat.attributeOf('content', 'role').should.equal('log')
      await chat.attributeOf('content', 'aria-relevant').should.equal('additions')
      await chat.attributeOf(chat.item('u1'), 'data-scroll-anchor').should.equal('true')
      await chat.tagNameOf(chat.button()).should.equal('button')
      await chat.attributeOf(chat.button(), 'type').should.equal('button')
      await chat.textOf(chat.button()).should.equal('Scroll to end')
      await a11yAudit()
    })

    test('@autoScroll turned on at the end follows the reply, and turned off stops', async function () {
      const transcript = new Transcript([new Row('u1', 60, true), new Row('a1', 400)])
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await chat.read('isAtEnd').should.be.true()

      transcript.row('a1').height = 500
      await chat.settle()
      const top = chat.scrollTop
      // without it, a growing reply is not followed
      await chat.read('isAtEnd').should.be.false()

      transcript.autoScroll = true
      await chat.settle()
      // turned on away from the end, it yanks no one down
      await chat.read('scrollTop').should.equal(top)

      await chat.scrollTo(chat.maxScrollTop)
      transcript.row('a1').height = 700
      await chat.settle()
      // at the end, it follows
      await chat.read('isAtEnd').should.be.true()
      // and says there is nothing below
      await chat.read('canScrollToEnd').should.be.false()

      transcript.autoScroll = false
      await chat.settle()
      transcript.row('a1').height = 900
      await chat.settle()
      // turned off, it lets the reply grow past the edge
      await chat.read('isAtEnd').should.be.false()
      // As upstream's, the end reads as reached until the reader scrolls: it was following.
      await chat.scrollBy(-40)
      await chat.read('canScrollToEnd').should.be.true()
      await chat.read('isButtonActive').should.be.true()
      await a11yAudit()
    })

    test('@autoScroll turned on while resting at the end follows from there', async function () {
      const transcript = new Transcript([new Row('u1', 60, true), new Row('a1', 400)])
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await chat.read('isAtEnd').should.be.true()
      transcript.autoScroll = true
      await chat.settle()
      transcript.row('a1').height = 600
      await chat.settle()
      await chat.read('isAtEnd').should.be.true()
      await a11yAudit()
    })

    test('@defaultScrollPosition changed after the render applies the new position, without hiding', async function () {
      const transcript = new Transcript([...turn(1, 200), ...turn(2, 400)])
      transcript.defaultScrollPosition = 'start'
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await chat.read('isAtStart').should.be.true()

      transcript.defaultScrollPosition = 'end'
      // the hold is for the first render only
      await chat.read('isPendingScroll').should.be.false()
      await chat.settle()
      await chat.read('isAtEnd').should.be.true()
      await chat.read('isPendingScroll').should.be.false()

      transcript.defaultScrollPosition = 'last-anchor'
      await chat.settle()
      await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)

      transcript.defaultScrollPosition = 'start'
      await chat.settle()
      await chat.read('isAtStart').should.be.true()
      await a11yAudit()
    })

    test('"last-anchor" goes by the last row marked @scrollAnchor, not the last row', async function () {
      const transcript = new Transcript([...turn(1, 200), ...turn(2, 400), new Row('n1', 100)])
      transcript.defaultScrollPosition = 'last-anchor'
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
      await a11yAudit()
    })

    test('"last-anchor" with no anchor, and a short transcript, open at the end', async function () {
      const transcript = new Transcript(plain('m1', 'm2', 'm3'))
      transcript.defaultScrollPosition = 'last-anchor'
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await the(chat.maxScrollTop > 0).should.be.true()
      // no anchor: the end
      await chat.read('isAtEnd').should.be.true()
      await chat.read('isPendingScroll').should.be.false()
      await a11yAudit()
    })

    test('@scrollEdgeThreshold: a gap this small at either edge does not count', async function () {
      // 320px of rows in a 300px viewport: 20px to scroll.
      const transcript = new Transcript([new Row('m1', 148), new Row('m2', 148)])
      transcript.defaultScrollPosition = 'start'
      transcript.scrollEdgeThreshold = 30
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await chat.read('maxScrollTop').should.equal(20)
      // at the top
      await chat.read('scrollable').should.eql({ start: false, end: false })
      // so the button stays out of the way
      await chat.read('isButtonActive').should.be.false()
      await chat.scrollTo(10)
      // in the middle
      await chat.read('scrollable').should.eql({ start: false, end: false })
      await chat.scrollTo(20)
      // at the bottom
      await chat.read('scrollable').should.eql({ start: false, end: false })
      await a11yAudit()
    })

    test('the default threshold, 8px: past it, an edge counts', async function () {
      const transcript = new Transcript([new Row('m1', 148), new Row('m2', 148)])
      transcript.defaultScrollPosition = 'start'
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await chat.read('scrollable').should.eql({ start: false, end: true })
      await chat.scrollTo(10)
      // 10px from each edge
      await chat.read('scrollable').should.eql({ start: true, end: true })
      await chat.scrollTo(14)
      // within 8px of the end
      await chat.read('scrollable').should.eql({ start: true, end: false })
      await a11yAudit()
    })

    test('@scrollMargin: jumps and anchored turns land that far from the top', async function () {
      const transcript = new Transcript([...turn(1, 300), ...turn(2, 300), ...turn(3, 300)])
      transcript.defaultScrollPosition = 'start'
      transcript.scrollMargin = 20
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await the(transcript.scroller.scrollToMessage('u2')).should.be.true()
      await chat.settle()
      // the provider's margin
      await the(Math.round(chat.itemTop('u2'))).should.equal(20)
      transcript.scroller.scrollToMessage('u2', { scrollMargin: 4 })
      await chat.settle()
      // a command can override it
      await the(Math.round(chat.itemTop('u2'))).should.equal(4)

      await chat.scrollTo(chat.maxScrollTop)
      transcript.append(new Row('u4', 60, true))
      await chat.settle()
      // a new turn: margin, then peek
      await the(Math.round(chat.itemTop('u4'))).should.equal(20 + PEEK)
      await a11yAudit()
    })

    test('data-autoscrolling marks a jump to the end while it runs', async function () {
      const transcript = new Transcript([...turn(1, 300), ...turn(2, 300)])
      transcript.defaultScrollPosition = 'start'
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await chat.read('isAutoscrolling').should.be.false()

      await the(transcript.scroller.scrollToEnd({ behavior: 'smooth' })).should.be.true()
      // on the root as the scroll sets off
      await chat.read('isAutoscrolling').should.be.true()
      // and on the viewport
      await chat.attributeOf('viewport', 'data-autoscrolling').should.equal('')
      await chat.settle()
      await chat.read('isAtEnd').should.be.true()
      // gone once it lands
      await chat.read('isAutoscrolling').should.be.false()
      await chat.attributeOf('viewport', 'data-autoscrolling').should.be.null()

      await the(transcript.scroller.scrollToStart({ behavior: 'auto' })).should.be.true()
      // a jump to the start is not one
      await chat.read('isAutoscrolling').should.be.false()
      await chat.settle()
      await chat.read('isAtStart').should.be.true()
      await a11yAudit()
    })
  })

  module('rows', function () {
    test('a row that becomes an anchor in place, the count unchanged, is placed as a new turn', async function () {
      const transcript = new Transcript([new Row('m1', 400), new Row('placeholder', 80)])
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await chat.read('isAtEnd').should.be.true()
      transcript.rows = [transcript.row('m1'), new Row('m2', 40, true)]
      await chat.settle()
      await the(Math.round(chat.itemTop('m2'))).should.equal(PEEK)
      await a11yAudit()
    })

    test('of several rows appended, the first anchor among them is the one placed', async function () {
      const transcript = new Transcript([...turn(1, 400)])
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      transcript.append(new Row('a1-more', 40), ...turn(2, 40), ...turn(3, 40))
      await chat.settle()
      await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
      await a11yAudit()
    })

    test('with @autoScroll following the end, a batch of turns keeps following', async function () {
      const transcript = new Transcript([...turn(1, 400)])
      transcript.autoScroll = true
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      transcript.append(...turn(2, 200), ...turn(3, 200))
      await chat.settle()
      // not pulled back to the first of them
      await chat.read('isAtEnd').should.be.true()
      await a11yAudit()
    })

    test('the room made below an anchored turn is no "more below"', async function () {
      const transcript = new Transcript([...turn(1, 400)])
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      transcript.append(new Row('u2', 60, true))
      await chat.settle()
      await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
      // a spacer below the turn
      await the(chat.scrollTop + 300 > chat.item('u2').offsetTop + 60).should.be.true()
      // but no row is hidden below
      await chat.read('canScrollToEnd').should.be.false()
      await chat.read('isButtonActive').should.be.false()
      await a11yAudit()
    })

    test('with @autoScroll, an anchored turn stays put as its reply grows, then its end is followed', async function () {
      const transcript = new Transcript([...turn(1, 400)])
      transcript.autoScroll = true
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      transcript.append(...turn(2, 40))
      await chat.settle()
      await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
      transcript.row('a2').height = 120
      await chat.settle()
      await the(Math.round(chat.itemTop('u2'))).should.equal(PEEK)
      // The reply fills the viewport: from here on it is followed.
      transcript.row('a2').height = 600
      await chat.settle()
      await chat.read('isAtEnd').should.be.true()
      transcript.row('a2').height = 700
      await chat.settle()
      await chat.read('isAtEnd').should.be.true()
      await a11yAudit()
    })

    test('with @autoScroll, the room below an anchored turn goes as the reader scrolls away', async function () {
      const transcript = new Transcript([...turn(1, 400)])
      transcript.autoScroll = true
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      transcript.append(...turn(2, 40))
      await chat.settle()
      const room = () => {
        const last = chat.item('a2')
        return chat.viewport.scrollHeight - last.offsetTop - last.offsetHeight
      }
      await the(room() > 50).should.be.true()
      await chat.scrollBy(-30)
      await chat.settle()
      await the(room()).should.equal(0)
      await chat.read('isAtEnd').should.be.true()
      await a11yAudit()
    })

    test('history prepended keeps the reader in place, with the browser not helping', async function () {
      const transcript = new Transcript(plain('m3', 'm4', 'm5', 'm6'))
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await chat.scrollTo(150)
      const before = chat.itemTop('m4')
      transcript.prepend(...plain('m1', 'm2'))
      await chat.settle()
      await the(chat.messageIds.slice(0, 2)).should.eql(['m1', 'm2'])
      // m4 stayed where it was
      await the(Math.abs(chat.itemTop('m4') - before) <= 1).should.be.true()
      await a11yAudit()
    })

    test('@preserveScrollOnPrepend={{false}} leaves the scroll position alone', async function () {
      const transcript = new Transcript(plain('m3', 'm4', 'm5', 'm6'))
      transcript.preserveScrollOnPrepend = false
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await chat.scrollTo(150)
      const before = chat.itemTop('m4')
      transcript.prepend(...plain('m1', 'm2'))
      await chat.settle()
      // the same scrollTop
      await chat.read('scrollTop').should.equal(150)
      // so the rows moved down by what came above them
      await the(Math.round(chat.itemTop('m4') - before)).should.equal(2 * (200 + GAP))
      await a11yAudit()
    })
  })

  module('scrollToMessage and the content padding', function () {
    // The content has 16px of block padding: a target lines up inside it, as upstream's does.
    const PADDING = 16

    async function setup() {
      const transcript = new Transcript([...turn(1, 300), ...turn(2, 300), ...turn(3, 300)])
      transcript.defaultScrollPosition = 'start'
      transcript.padding = PADDING
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      return { transcript, chat }
    }

    test('align start: the padding, then the margin, above the row', async function () {
      const { transcript, chat } = await setup()
      transcript.scroller.scrollToMessage('u2')
      await chat.settle()
      await the(Math.round(chat.itemTop('u2'))).should.equal(PADDING)
      transcript.scroller.scrollToMessage('u2', { scrollMargin: 8 })
      await chat.settle()
      await the(Math.round(chat.itemTop('u2'))).should.equal(PADDING + 8)
      await a11yAudit()
    })

    test('align center: in the middle of the viewport inside its padding', async function () {
      const { transcript, chat } = await setup()
      transcript.scroller.scrollToMessage('u2', { align: 'center' })
      await chat.settle()
      const inset = 300 - 2 * PADDING
      await the(Math.round(chat.itemTop('u2'))).should.equal(PADDING + (inset - 60) / 2)
      await a11yAudit()
    })

    test('align end: its bottom the padding above the viewport bottom', async function () {
      const { transcript, chat } = await setup()
      transcript.scroller.scrollToMessage('u2', { align: 'end' })
      await chat.settle()
      await the(Math.round(chat.itemTop('u2'))).should.equal(300 - PADDING - 60)
      await a11yAudit()
    })

    test('align nearest: a row in view stays put, one out of view comes to the nearer edge', async function () {
      const { transcript, chat } = await setup()
      transcript.scroller.scrollToMessage('u1', { align: 'nearest' })
      await chat.settle()
      // u1 is in view already
      await chat.read('isAtStart').should.be.true()

      transcript.scroller.scrollToMessage('a1', { align: 'nearest' })
      await chat.settle()
      // a1 runs past the bottom: its bottom comes up to the padding
      await the(Math.round(chat.itemTop('a1'))).should.equal(300 - PADDING - 300)

      transcript.scroller.scrollToMessage('u3', { align: 'nearest' })
      await chat.settle()
      // below: to the bottom
      await the(Math.round(chat.itemTop('u3'))).should.equal(300 - PADDING - 60)

      transcript.scroller.scrollToMessage('u1', { align: 'nearest' })
      await chat.settle()
      // above: to the top
      await the(Math.round(chat.itemTop('u1'))).should.equal(PADDING)
      await a11yAudit()
    })

    test('the end counts the bottom padding', async function () {
      const { transcript, chat } = await setup()
      transcript.scroller.scrollToEnd()
      await chat.settle()
      // a3 ends 16px up
      await the(Math.round(chat.itemTop('a3') + 300)).should.equal(300 - PADDING)
      await chat.read('canScrollToEnd').should.be.false()
      await a11yAudit()
    })
  })

  module('visibility', function () {
    test('Visibility tracks the reader only while one is rendered', async function () {
      const transcript = new Transcript([...turn(1, 300), ...turn(2, 300), ...turn(3, 300)])
      transcript.defaultScrollPosition = 'start'
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      // nothing watches yet
      await the(transcript.scroller.state.visibility).should.eql(EMPTY)

      transcript.watching = true
      await chat.settle()
      await the(transcript.scroller.state.visibility).should.eql({
        currentAnchorId: 'u1',
        visibleMessageIds: ['u1', 'a1'],
      })

      transcript.watching = false
      await chat.settle()
      // none rendered: cleared
      await the(transcript.scroller.state.visibility).should.eql(EMPTY)
      await chat.scrollTo(chat.item('u2').offsetTop - PEEK)
      // and no longer tracked
      await the(transcript.scroller.state.visibility).should.eql(EMPTY)
      await a11yAudit()
    })

    test('observeVisibility() tracks until the last watcher stops', async function () {
      const transcript = new Transcript([...turn(1, 300), ...turn(2, 300), ...turn(3, 300)])
      transcript.defaultScrollPosition = 'start'
      await renderTranscript(transcript)
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      const { state } = transcript.scroller
      const stopFirst = state.observeVisibility()
      const stopSecond = state.observeVisibility()
      await chat.settle()
      await the(state.visibility.currentAnchorId).should.equal('u1')

      stopFirst()
      stopFirst()
      await chat.scrollTo(chat.item('u2').offsetTop - PEEK)
      // one still watches
      await the(state.visibility.currentAnchorId).should.equal('u2')

      stopSecond()
      await chat.settle()
      // the last one stopped
      await the(state.visibility).should.eql(EMPTY)
      await chat.scrollTo(chat.item('u3').offsetTop - PEEK)
      await the(state.visibility).should.eql(EMPTY)
      await a11yAudit()
    })
  })

  module('the parts', function () {
    test('@as renders each part as another tag, and the scroller still works', async function () {
      const transcript = new Transcript([...turn(1, 300), ...turn(2, 300)])
      let api: MessageScrollerApi | undefined
      const keep = (s: MessageScrollerApi) => void (api = s)
      await render(
        <template>
          <div style="height: 300px; width: 320px">
            <MessageScrollerProvider @defaultScrollPosition="start" as |s|>
              {{keep s}}
              <s.Root @as="section" @name="chat" style="position: relative; height: 100%">
                <s.Viewport @as="section" style="height: 100%; overflow-y: auto">
                  <s.Content @as="section" style="display: flex; flex-direction: column; gap: 24px">
                    {{#each transcript.rows key="id" as |row|}}
                      <s.Item
                        @as="article"
                        @messageId={{row.id}}
                        @scrollAnchor={{row.anchor}}
                        style={{row.style}}
                      >{{row.id}}</s.Item>
                    {{/each}}
                  </s.Content>
                </s.Viewport>
                <s.Button @as="div" role="button" tabindex="0" @behavior="auto" />
              </s.Root>
            </MessageScrollerProvider>
          </div>
        </template>,
      )
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await chat.tagNameOf().should.equal('section')
      await chat.tagNameOf('viewport').should.equal('section')
      await chat.attributeOf('viewport', 'role').should.equal('region')
      await chat.tagNameOf('content').should.equal('section')
      await chat.attributeOf('content', 'role').should.equal('log')
      await chat.tagNameOf(chat.item('u1')).should.equal('article')
      await chat.tagNameOf(chat.button()).should.equal('div')
      await chat.attributeOf(chat.button(), 'tabindex').should.equal('0')
      await the(api!.scrollToMessage('u2')).should.be.true()
      await chat.settle()
      await the(Math.round(chat.itemTop('u2'))).should.equal(0)
      await chat.clickButton()
      await chat.read('isAtEnd').should.be.true()
      await chat.attributeOf(chat.button(), 'tabindex').should.equal('-1')
      await chat.attributeOf(chat.button(), 'inert').should.not.be.null()
      await a11yAudit()
    })

    test('the button runs a click listener of yours first, and preventDefault() stops its scroll', async function () {
      const transcript = new Transcript([...turn(1, 300), ...turn(2, 300)])
      const clicks: string[] = []
      const take = (event: MouseEvent) => {
        clicks.push('yours')
        if (clicks.length === 1) event.preventDefault()
      }
      await render(
        <template>
          <div style="height: 300px; width: 320px">
            <MessageScrollerProvider @defaultScrollPosition="start" as |s|>
              <s.Root @name="chat" style="position: relative; height: 100%">
                <s.Viewport style="height: 100%; overflow-y: auto">
                  <s.Content style="display: flex; flex-direction: column; gap: 24px">
                    {{#each transcript.rows key="id" as |row|}}
                      <s.Item @messageId={{row.id}} style={{row.style}}>{{row.id}}</s.Item>
                    {{/each}}
                  </s.Content>
                </s.Viewport>
                <s.Button @behavior="auto" {{on "click" take}} />
              </s.Root>
            </MessageScrollerProvider>
          </div>
        </template>,
      )
      const chat = new MessageScrollerHarness('chat')
      await chat.settle()
      await chat.clickButton()
      await the(clicks).should.eql(['yours'])
      // prevented: it did not scroll
      await chat.read('isAtStart').should.be.true()
      await chat.read('isButtonActive').should.be.true()
      await chat.clickButton()
      await the(clicks).should.eql(['yours', 'yours'])
      // not prevented: it scrolled
      await chat.read('isAtEnd').should.be.true()
      await a11yAudit()
    })
  })
})

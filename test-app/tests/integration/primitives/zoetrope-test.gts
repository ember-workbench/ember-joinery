/* global ScrollToOptions -- a DOM type, which ESLint's browser globals don't list */
import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Zoetrope } from '@ember-joinery/primitives/zoetrope'
import { ZoetropeHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** A track 400px wide, with items 200px wide and the default 8px gap: two in view at once. */
const Styles = <template>
  <style>
    .track {
      width: 400px;
    }
    .track a {
      display: block;
      width: 200px;
    }
  </style>
</template>

/** 1 to `count`, for that many cards. */
const range = (count: number) => Array.from({ length: count }, (_, i) => i + 1)

/** Records each `scrollBy` call's behavior on the zoetrope's track, and still scrolls. */
function spyOnScrollBy(zoetrope: ZoetropeHarness): string[] {
  const behaviors: string[] = []
  const track = zoetrope.scroller
  const original = track.scrollBy.bind(track)
  track.scrollBy = ((options: ScrollToOptions) => {
    behaviors.push(String(options.behavior))
    original(options)
  }) as typeof track.scrollBy
  return behaviors
}

/**
 * Holds each `scrollBy` on the zoetrope's track for `count` animation frames before it sets
 * off, as a smooth scroll on a busy page can take a while to start.
 */
function holdScrollBy(zoetrope: ZoetropeHarness, count: number): void {
  const track = zoetrope.scroller
  const original = track.scrollBy.bind(track)
  track.scrollBy = ((options: ScrollToOptions) => {
    void (async () => {
      for (let i = 0; i < count; i++) await new Promise(requestAnimationFrame)
      original(options)
    })()
  }) as typeof track.scrollBy
}

/**
 * Makes `matchMedia('(prefers-reduced-motion: reduce)')` match, as a system asking for reduced
 * motion does, until the returned function puts it back.
 */
function preferReducedMotion(): () => void {
  const original = window.matchMedia
  window.matchMedia = ((query: string) => {
    const list = original.call(window, query)
    if (!/prefers-reduced-motion:\s*reduce/.test(query)) return list
    // The list's `matches` is a getter: answer from one of our own on top of it.
    return Object.create(list, { matches: { value: true }, media: { value: query } })
  }) as typeof window.matchMedia
  return () => {
    window.matchMedia = original
  }
}

module('Integration | primitives | zoetrope', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a section with a header, the default controls and a track', async function () {
    await render(
      <template>
        <Styles />
        <Zoetrope @name="cards" class="track" aria-label="Cards">
          <:header><h2>Heading</h2></:header>
          <:content>
            <a href="/cards/1">Card 1</a>
            <a href="/cards/2">Card 2</a>
            <a href="/cards/3">Card 3</a>
          </:content>
        </Zoetrope>
      </template>,
    )
    const zoetrope = new ZoetropeHarness('cards')

    await zoetrope.tagNameOf().should.equal('section')
    await zoetrope.attributeOf('element', 'data-jn-zoetrope').should.not.be.null()
    await zoetrope.textOf('header').should.equal('Heading')
    await zoetrope.attributeOf('header', 'data-jn-zoetrope-header').should.not.be.null()
    await zoetrope.attributeOf('controls', 'data-jn-zoetrope-controls').should.not.be.null()
    await zoetrope.attributeOf('scroller', 'data-jn-zoetrope-scroller').should.not.be.null()
    await the(zoetrope.items).should.have.length(3)
    await zoetrope.textOf('leftButton').should.equal('Left')
    await zoetrope.attributeOf('leftButton', 'type').should.equal('button')
    await zoetrope.textOf('rightButton').should.equal('Right')

    const track = getComputedStyle(zoetrope.scroller)
    // its layout rules apply
    await the(track.display).should.equal('flex')
    await the(track.flexWrap).should.equal('nowrap')
    await the(track.overflowX).should.equal('scroll')
    await the(track.scrollSnapType).should.equal('x mandatory')
    // items keep their width
    await the(getComputedStyle(zoetrope.items[0]!).flexShrink).should.equal('0')
    await the(getComputedStyle(zoetrope.items[0]!).scrollSnapAlign).should.equal('start')
    await a11yAudit()
  })

  test('it counts the items in view', async function () {
    await render(
      <template>
        <Styles />
        <Zoetrope class="track" aria-label="Cards">
          <:content>
            {{#each (range 7) as |n|}}<a href="/cards/{{n}}">Card {{n}}</a>{{/each}}
          </:content>
        </Zoetrope>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    await zoetrope.read('visibleItemCount').should.equal(2)
    await zoetrope.read('visibleItems').should.eql(zoetrope.items.slice(0, 2))
    await a11yAudit()
  })

  test('@gap and @offset set the space between and around the items', async function () {
    await render(
      <template>
        <Zoetrope @gap={{10}} @offset={{40}} aria-label="Cards">
          <:header><h2>Heading</h2></:header>
          <:content>
            <a href="/cards/1">Card</a>
            <a href="/cards/2">Card</a>
          </:content>
        </Zoetrope>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    const track = getComputedStyle(zoetrope.scroller)
    // the gap
    await the(track.columnGap).should.equal('10px')
    // the offset, at the start
    await the(track.paddingInlineStart).should.equal('40px')
    // and at the end
    await the(track.paddingInlineEnd).should.equal('40px')
    // where the items snap to
    await the(track.scrollPaddingInlineStart).should.equal('40px')
    await zoetrope.styleOf('header', 'padding-inline-start').should.equal('40px')
    await the(zoetrope.element.style.getPropertyValue('--zoetrope-gap')).should.equal('10px')
    await a11yAudit()
  })

  test('the controls show only when the items overflow', async function () {
    await render(
      <template>
        <Zoetrope @name="short" aria-label="Short">
          <:content>
            <a href="/cards/1">Card</a>
          </:content>
        </Zoetrope>
        <Styles />
        <Zoetrope @name="long" class="track" aria-label="Long">
          <:content>
            <a href="/cards/1">Card</a>
            <a href="/cards/2">Card</a>
            <a href="/cards/3">Card</a>
          </:content>
        </Zoetrope>
      </template>,
    )
    // nothing to scroll
    await the(new ZoetropeHarness('short').controls).should.equal(null)
    await the(new ZoetropeHarness('long').controls).should.not.equal(null)
    await a11yAudit()
  })

  test('the buttons scroll a page at a time, and are disabled at their ends', async function () {
    await render(
      <template>
        <Styles />
        <Zoetrope class="track" aria-label="Cards">
          <:header><h2>Header</h2></:header>
          <:content>
            <a href="/cards/1">Card 1</a>
            <a href="/cards/2">Card 2</a>
            <a href="/cards/3">Card 3</a>
          </:content>
        </Zoetrope>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    // nothing to the left at the start
    await zoetrope.read('canScrollLeft').should.be.false()
    await zoetrope.read('canScrollRight').should.be.true()

    // The default, smooth scrolling: the harness waits for the scroll to end.
    await zoetrope.scrollRight()
    // the second card is at the start
    await zoetrope.read('scrolled').should.equal(208)
    await zoetrope.read('canScrollLeft').should.be.true()
    // the third card is still 8px short
    await zoetrope.read('canScrollRight').should.be.true()

    await zoetrope.scrollRight()
    // as far as it goes
    await zoetrope.read('scrolled').should.equal(216)
    // and that is the end
    await zoetrope.read('canScrollRight').should.be.false()

    await zoetrope.scrollLeft()
    // a page back: the card before the first in view
    await zoetrope.read('scrolled').should.equal(208)
    await zoetrope.scrollLeft()
    await zoetrope.read('scrolled').should.equal(0)
    await zoetrope.read('canScrollLeft').should.be.false()
    await a11yAudit()
  })

  test('<:controls> takes buttons of your own', async function () {
    await render(
      <template>
        <Styles />
        <Zoetrope class="track" @scrollBehavior="instant" aria-label="Cards">
          <:controls as |z|>
            <div class="my-controls" data-test-controls>
              <button
                type="button"
                data-test-jn-part="scroll-left"
                data-test-previous
                disabled={{z.cannotScrollLeft}}
                {{on "click" z.scrollLeft}}
              >Previous</button>
              <button
                type="button"
                data-test-jn-part="scroll-right"
                data-test-next
                disabled={{z.cannotScrollRight}}
                {{on "click" z.scrollRight}}
              >Next</button>
              {{#if z.canScroll}}<span class="can-scroll" data-test-can-scroll>More</span>{{/if}}
            </div>
          </:controls>
          <:content>
            {{#each (range 6) as |n|}}<a href="/cards/{{n}}">Card {{n}}</a>{{/each}}
          </:content>
        </Zoetrope>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    await fixture('controls').locate().should.not.be.absent()
    // given canScroll
    await fixture('can-scroll').locate().should.not.be.absent()
    // no default controls
    await zoetrope.read('controls').should.equal(null)

    await fixture('next').locate().click()
    await zoetrope.read('scrolled').should.equal(208)
    await fixture('previous').locate().click()
    await zoetrope.read('scrolled').should.equal(0)
    // the harness drives buttons marked as its parts
    await zoetrope.read('canScrollLeft').should.be.false()
    await zoetrope.scrollRight()
    await zoetrope.read('scrolled').should.equal(208)
    await a11yAudit()
  })

  test('Tab moves to the next item and brings it to the start', async function () {
    await render(
      <template>
        <Styles />
        <Zoetrope class="track" @scrollBehavior="instant" aria-label="Cards">
          <:content>
            <a href="/cards/1">Card 1</a>
            <a href="/cards/2">Card 2</a>
            <a href="/cards/3">Card 3</a>
            <a href="/cards/4">Card 4</a>
          </:content>
        </Zoetrope>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    await zoetrope.focusItem(1)
    await tab()
    await zoetrope.read('focusedIndex').should.equal(2)
    // the third card is at the start
    await zoetrope.read('scrolled').should.equal(416)

    await tab({ shift: true })
    // Shift+Tab goes back
    await zoetrope.read('focusedIndex').should.equal(1)
    await zoetrope.read('scrolled').should.equal(208)
    await a11yAudit()
  })

  test('Tab never traps the keyboard: an item that can’t take focus leaves Tab to the browser', async function () {
    await render(
      <template>
        <Zoetrope aria-label="Cards">
          <:content>
            <a href="/cards/1" id="first">Card</a>
            <div>Not focusable</div>
            <a href="/cards/2" id="second" data-test-second>Card</a>
            <a href="/cards/3" id="third" data-test-third>Card</a>
          </:content>
        </Zoetrope>
        <button type="button" id="after" data-test-after>After</button>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    const cancelled: boolean[] = []
    const listener = (event: KeyboardEvent) => cancelled.push(event.defaultPrevented)
    document.addEventListener('keydown', listener)

    await zoetrope.focusItem(0)
    await tab()
    // the browser moved on past the div
    await fixture('second').isFocusedAt().should.be.true()
    await tab()
    // the zoetrope moved to the next item
    await fixture('third').isFocusedAt().should.be.true()
    await tab()
    // past the last item, out of the zoetrope
    await fixture('after').isFocusedAt().should.be.true()
    document.removeEventListener('keydown', listener)
    await the(cancelled).should.eql([false, true, false])
    await a11yAudit()
  })

  test('Tab inside an item is left to the browser', async function () {
    await render(
      <template>
        <Zoetrope aria-label="Cards">
          <:content>
            <div><button type="button" id="a" data-test-a>A</button><button
                type="button"
                id="b"
                data-test-b
              >B</button></div>
            <div><button type="button" id="c">C</button></div>
          </:content>
        </Zoetrope>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    await fixture('a').locate().click()
    await tab()
    // the next button in the same item
    await fixture('b').isFocusedAt().should.be.true()
    // and no scroll
    await zoetrope.read('scrolled').should.equal(0)
    await a11yAudit()
  })

  test('it scrolls smoothly by default, as @scrollBehavior says, and instantly for reduced motion', async function () {
    await render(
      <template>
        <Styles />
        <Zoetrope @name="default" class="track" aria-label="Default">
          <:content>{{#each (range 4) as |n|}}<a href="/cards/{{n}}">Card
                {{n}}</a>{{/each}}</:content>
        </Zoetrope>
        <Zoetrope @name="instant" class="track" @scrollBehavior="instant" aria-label="Instant">
          <:content>{{#each (range 4) as |n|}}<a href="/cards/{{n}}">Card
                {{n}}</a>{{/each}}</:content>
        </Zoetrope>
      </template>,
    )
    const smooth = new ZoetropeHarness('default')
    const instant = new ZoetropeHarness('instant')
    const smoothCalls = spyOnScrollBy(smooth)
    const instantCalls = spyOnScrollBy(instant)

    await smooth.scrollRight()
    await instant.scrollRight()
    await the(smoothCalls).should.eql(['smooth'])
    await the(instantCalls).should.eql(['instant'])

    const restore = preferReducedMotion()
    try {
      await smooth.scrollLeft()
      // reduced motion: always instant
      await the(smoothCalls).should.eql(['smooth', 'instant'])
      await smooth.read('scrolled').should.equal(0)
    } finally {
      restore()
    }
    await a11yAudit()
  })

  test('a smooth scroll that is slow to set off is waited for, not taken for one that ended', async function () {
    await render(
      <template>
        <Styles />
        <Zoetrope class="track" aria-label="Cards">
          <:content>{{#each (range 4) as |n|}}<a href="/cards/{{n}}">Card
                {{n}}</a>{{/each}}</:content>
        </Zoetrope>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    // Longer than the three still frames that count as the end of a scroll that goes nowhere.
    holdScrollBy(zoetrope, 8)

    await zoetrope.scrollRight()
    // it waited for the scroll to start, then to end
    await zoetrope.read('scrolled').should.equal(208)
    await zoetrope.read('canScrollLeft').should.be.true()
    await zoetrope.scrollLeft()
    // and back
    await zoetrope.read('scrolled').should.equal(0)
    await zoetrope.read('canScrollLeft').should.be.false()
    await a11yAudit()
  })

  test('the default buttons’ text can be replaced', async function () {
    await render(
      <template>
        <Styles />
        <Zoetrope
          class="track"
          @scrollLeftLabel="Previous cards"
          @scrollRightLabel="Next cards"
          aria-label="Cards"
        >
          <:content>{{#each (range 4) as |n|}}<a href="/cards/{{n}}">Card
                {{n}}</a>{{/each}}</:content>
        </Zoetrope>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    await zoetrope.textOf('leftButton').should.equal('Previous cards')
    await zoetrope.textOf('rightButton').should.equal('Next cards')
    await a11yAudit()
  })

  test('right to left: the track starts on the right, and left and right keep their sides', async function () {
    await render(
      <template>
        <Styles />
        <DirectionProvider @dir="rtl">
          <Zoetrope class="track" @scrollBehavior="instant" aria-label="بطاقات">
            <:content>
              <a href="/cards/1">بطاقة 1</a>
              <a href="/cards/2">بطاقة 2</a>
              <a href="/cards/3">بطاقة 3</a>
            </:content>
          </Zoetrope>
        </DirectionProvider>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    const [first] = zoetrope.items
    const track = zoetrope.scroller.getBoundingClientRect()
    // the first card is at the right
    await the(Math.abs(first!.getBoundingClientRect().right - track.right) < 1).should.be.true()
    // the offset is on the start side
    await zoetrope
      .styleOf('scroller', 'padding-right')
      .should.equal(getComputedStyle(zoetrope.scroller).paddingInlineStart)
    // nothing to the right at the start
    await zoetrope.read('canScrollRight').should.be.false()
    await zoetrope.read('canScrollLeft').should.be.true()

    await zoetrope.scrollLeft()
    // left shows the next cards
    await zoetrope.read('scrolled').should.equal(208)
    // scrolled towards the left
    await the(zoetrope.scroller.scrollLeft < 0).should.be.true()
    await zoetrope.read('canScrollRight').should.be.true()
    await zoetrope.scrollLeft()
    await zoetrope.read('scrolled').should.equal(216)
    // and that is the end
    await zoetrope.read('canScrollLeft').should.be.false()

    await zoetrope.scrollRight()
    await zoetrope.scrollRight()
    // right goes back
    await zoetrope.read('scrolled').should.equal(0)
    await zoetrope.read('canScrollRight').should.be.false()
    await a11yAudit()
  })

  test('app CSS wins over its layout rules', async function () {
    await render(
      <template>
        <style>
          .roomy [data-jn-zoetrope-scroller] {
            padding-block: 24px;
          }
        </style>
        <Zoetrope class="roomy" aria-label="Cards">
          <:content><a href="/cards/1">Card</a></:content>
        </Zoetrope>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    await zoetrope.styleOf('scroller', 'padding-top').should.equal('24px')
    await a11yAudit()
  })

  test('the content can change', async function () {
    await render(
      <template>
        <Styles />
        <Zoetrope class="track" aria-label="Cards">
          <:content><a href="/cards/1">Card 1</a></:content>
        </Zoetrope>
      </template>,
    )
    const zoetrope = new ZoetropeHarness()
    await zoetrope.read('controls').should.equal(null)

    const track = zoetrope.scroller
    for (const n of [2, 3]) {
      const card = document.createElement('a')
      card.href = `#${n}`
      card.textContent = 'Card'
      track.append(card)
    }
    await settled()
    await new Promise(requestAnimationFrame)
    await settled()
    // new items that overflow bring the controls
    await zoetrope.read('controls').should.not.equal(null)
    await a11yAudit()
  })
})

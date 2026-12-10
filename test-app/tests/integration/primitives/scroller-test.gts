/* global ScrollToOptions -- a DOM type, which ESLint's browser globals don't list */
import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import Component from '@glimmer/component'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Scroller, type ScrollerControls } from '@ember-joinery/primitives/scroller'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { ScrollerHarness, the } from '@ember-joinery/test-support'
import { PanelHarness } from 'test-app/tests/helpers/harnesses/primitives/scroller'

/** A box of content twice as wide and several times as tall as the Scroller around it. */
const BigContent = <template>
  <div style="width: 200%; height: 1000px;">Content</div>
</template>

/**
 * The Scroller's functions on buttons outside it, as upstream's demo has them (a button inside
 * would scroll itself into view as it takes focus).
 */
class Demo extends Component {
  controls: ScrollerControls | undefined
  capture = (controls: ScrollerControls) => {
    this.controls = controls
  }
  scroll = (edge: keyof ScrollerControls) => this.controls?.[edge]()

  <template>
    <Scroller @name="demo" style="height: 200px; width: 300px;" as |s|>
      {{this.capture s}}
      <BigContent />
    </Scroller>
    <button
      type="button"
      id="left"
      data-test-left
      {{on "click" (fn this.scroll "scrollToLeft")}}
    >Left</button>
    <button
      type="button"
      id="right"
      data-test-right
      {{on "click" (fn this.scroll "scrollToRight")}}
    >Right</button>
    <button
      type="button"
      id="top"
      data-test-top
      {{on "click" (fn this.scroll "scrollToTop")}}
    >Top</button>
    <button
      type="button"
      id="bottom"
      data-test-bottom
      {{on "click" (fn this.scroll "scrollToBottom")}}
    >Bottom</button>
    <button
      type="button"
      id="start"
      data-test-start
      {{on "click" (fn this.scroll "scrollToStart")}}
    >Start</button>
    <button
      type="button"
      id="end"
      data-test-end
      {{on "click" (fn this.scroll "scrollToEnd")}}
    >End</button>
  </template>
}

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/**
 * Holds each `scrollTo` on `element` for `count` animation frames before it sets off, as a
 * smooth scroll on a busy page can take a while to start.
 */
function holdScrollTo(element: HTMLElement, count: number): void {
  const original = element.scrollTo.bind(element)
  element.scrollTo = ((options: ScrollToOptions) => {
    void (async () => {
      for (let i = 0; i < count; i++) await new Promise(requestAnimationFrame)
      original(options)
    })()
  }) as typeof element.scrollTo
}

module('Integration | primitives | scroller', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a scrollable element a keyboard can reach', async function () {
    await render(<template><Demo /></template>)
    const scroller = new ScrollerHarness('demo')

    await scroller.tagNameOf('element').should.equal('div')
    await scroller.attributeOf('element', 'data-jn-scroller').should.not.be.null()
    await scroller.attributeOf('element', 'tabindex').should.equal('0')
    await scroller.read('isFocusable').should.be.true()
    // it scrolls
    await scroller.styleOf('element', 'overflow').should.equal('auto')
    // it starts at the top left
    await the(scroller.isAtTop && scroller.isAtLeft).should.be.true()
    // the content overflows
    await the(scroller.range.top > 0 && scroller.range.left > 0).should.be.true()

    await scroller.focus()
    await scroller.isFocusedAt('element').should.be.true()
    await a11yAudit() // scrollable-region-focusable: the tabindex lets a keyboard scroll it
  })

  test('each function scrolls to its edge, in the next frame', async function () {
    await render(<template><Demo /></template>)
    const scroller = new ScrollerHarness('demo')
    const { top, left } = scroller.range

    await fixture('right').locate().click()
    // right
    await scroller.read('position').should.eql({ top: 0, left })
    await fixture('bottom').locate().click()
    // bottom, keeping the left
    await scroller.read('position').should.eql({ top, left })
    await the(scroller.isAtBottom && scroller.isAtRight).should.be.true()
    await fixture('left').locate().click()
    // left
    await scroller.read('position').should.eql({ top, left: 0 })
    await fixture('top').locate().click()
    // top
    await scroller.read('position').should.eql({ top: 0, left: 0 })
    await fixture('end').locate().click()
    // the end is the right, left to right
    await scroller.read('isAtRight').should.be.true()
    await fixture('start').locate().click()
    // and the start the left
    await scroller.read('isAtLeft').should.be.true()
    await a11yAudit()
  })

  test('a call in each new row follows the content, once it has rendered', async function () {
    class Feed {
      @tracked lines = ['one']
    }
    // Not `log`, which in a template is Ember's own `log` helper.
    const feed = new Feed()
    await render(
      <template>
        <Scroller @name="log" style="height: 60px;" as |s|>
          {{#each feed.lines as |line|}}
            <p style="height: 40px; margin: 0;">{{line}}</p>
            {{! Each row that renders calls it, so a new row scrolls the log down. }}
            {{(s.scrollToBottom)}}
          {{/each}}
        </Scroller>
      </template>,
    )
    const scroller = new ScrollerHarness('log')
    // nothing to scroll yet
    await the(scroller.range.top).should.equal(0)

    feed.lines = [...feed.lines, 'two', 'three', 'four']
    await settled()
    await the(scroller.range.top > 0).should.be.true()
    // it followed the new lines
    await scroller.read('isAtBottom').should.be.true()
    await a11yAudit()
  })

  test('a later call in the same frame wins', async function () {
    await render(<template><Demo /></template>)
    const scroller = new ScrollerHarness('demo')
    // Native clicks, with no settle between them, so both calls fall in the same frame.
    fixture('bottom').element.click()
    fixture('top').element.click()
    await settled()
    // only the last one ran
    await scroller.read('isAtTop').should.be.true()
    await a11yAudit()
  })

  test('a smooth scroll that is slow to set off is waited for, not taken for one that ended', async function () {
    await render(
      <template>
        <style>
          [data-test-jn-name="demo"] {
            scroll-behavior: smooth;
          }
        </style>
        <Demo />
      </template>,
    )
    const scroller = new ScrollerHarness('demo')
    await scroller.styleOf('element', 'scroll-behavior').should.equal('smooth')
    // Longer than the three still frames that count as the end of a scroll that goes nowhere.
    holdScrollTo(scroller.element, 8)

    await fixture('bottom').locate().click()
    // settled() waited for the scroll to start, then to end
    await scroller.read('isAtBottom').should.be.true()
    await fixture('right').locate().click()
    await the(scroller.isAtRight && scroller.isAtBottom).should.be.true()
    await fixture('top').locate().click()
    // and back
    await scroller.read('isAtTop').should.be.true()
    await a11yAudit()
  })

  test('right to left: left and right are the sides they name, start and end follow the text', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Demo />
        </DirectionProvider>
      </template>,
    )
    const scroller = new ScrollerHarness('demo')
    // right to left, it starts at the right
    await scroller.read('isAtRight').should.be.true()

    await fixture('left').locate().click()
    // left
    await scroller.read('isAtLeft').should.be.true()
    // scrollLeft is negative
    await the(scroller.position.left).should.equal(-scroller.range.left)
    await fixture('right').locate().click()
    // right
    await scroller.read('isAtRight').should.be.true()
    await fixture('end').locate().click()
    // the end is the left, right to left
    await scroller.read('isAtLeft').should.be.true()
    await fixture('start').locate().click()
    // and the start the right
    await scroller.read('isAtRight').should.be.true()
    await a11yAudit()
  })

  test('it is a wrapper: a part inside it belongs to the component around it', async function () {
    await render(
      <template>
        <section data-test-jn="panel" aria-label="Panel">
          <Scroller style="height: 40px;">
            <p data-test-jn-part="body" style="height: 200px;">Body</p>
          </Scroller>
        </section>
      </template>,
    )
    const panel = new PanelHarness()
    // the panel finds its part in the Scroller
    await panel.textOf(panel.part('body')).should.equal('Body')
    const scroller = panel.find(ScrollerHarness)
    // and the Scroller is inside the panel
    await scroller.read('exists').should.be.true()
    // the Scroller has no parts of its own
    await the(scroller.parts('body')).should.eql([])
    await a11yAudit()
  })

  test('the harness scrolls it as a user would', async function () {
    await render(<template><Demo /></template>)
    const scroller = new ScrollerHarness('demo')

    await scroller.scrollTo({ top: 50 })
    await the(scroller.position.top).should.equal(50)
    await the(scroller.isAtTop || scroller.isAtBottom).should.be.false()
    await scroller.scrollTo({ top: scroller.range.top, left: scroller.range.left })
    await the(scroller.isAtBottom && scroller.isAtRight).should.be.true()
    await a11yAudit()
  })

  test('what is inside keeps its own styles: joinery.css leaves a wrapper’s content alone', async function () {
    await render(
      <template>
        <Scroller style="height: 40px;">
          <p id="inside" data-test-inside>Body</p>
        </Scroller>
        <p id="outside" data-test-outside>Body</p>
      </template>,
    )
    const outside = await fixture('outside').styleOf('element', 'margin-top')
    // the paragraph keeps its margin
    await fixture('inside').styleOf('element', 'margin-top').should.equal(outside)
    await fixture('inside').styleOf('element', 'margin-top').should.not.equal('0px')
    await a11yAudit()
  })

  test('app CSS wins over its own', async function () {
    await render(
      <template>
        <style>
          .clipped {
            overflow: hidden;
          }
        </style>
        <Scroller class="clipped" style="height: 40px;">
          <p style="height: 200px;">Body</p>
        </Scroller>
      </template>,
    )
    const scroller = new ScrollerHarness()
    await scroller.styleOf('element', 'overflow').should.equal('hidden')
    await a11yAudit()
  })
})

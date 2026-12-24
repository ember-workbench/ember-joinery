import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ScrollArea,
  ScrollAreaScrollbar,
  ScrollAreaThumb,
  scrollFromPointer,
  thumbOffset,
  thumbSize,
  type ScrollAreaType,
} from '@ember-joinery/primitives/scroll-area'
import { ScrollAreaHarness, the } from '@ember-joinery/test-support'

const ITEMS = Array.from({ length: 30 }, (_, i) => `Item ${i + 1}`)
const AREA = 'width: 200px; height: 100px'
// Joinery's primitives have no styles: the tests give the scrollbar and thumb a size.
const BAR = 'display: flex; padding: 1px; width: 10px'
const HBAR = 'display: flex; flex-direction: column; padding: 1px; height: 10px'
const THUMB = 'flex: 1; background: gray'

module('Integration | primitives | scroll-area', function (hooks) {
  setupRenderingTest(hooks)

  test('the viewport scrolls with its own scrollbars hidden, and the area draws its own', async function () {
    await render(
      <template>
        <ScrollArea @name="list" @type="always" style={{AREA}} as |s|>
          <s.Viewport style="height: 100%">
            {{#each ITEMS as |item|}}<div style="height: 20px">{{item}}</div>{{/each}}
          </s.Viewport>
          <s.Scrollbar style={{BAR}} as |bar|><bar.Thumb style={{THUMB}} /></s.Scrollbar>
        </ScrollArea>
      </template>,
    )
    const list = new ScrollAreaHarness('list')
    const viewport = list.viewport
    await list.attributeOf('element', 'data-slot').should.equal('scroll-area')
    await list.styleOf('element', 'position').should.equal('relative')
    await list.styleOf('viewport', 'overflow-y').should.equal('scroll')
    // no horizontal scrollbar
    await list.styleOf('viewport', 'overflow-x').should.equal('hidden')
    await list.styleOf('viewport', 'scrollbar-width').should.equal('none')
    // a keyboard can scroll it
    await list.attributeOf('viewport', 'tabindex').should.equal('0')
    // the content is taller than the viewport
    await list.read('maxScrollTop').should.not.be.below(500)

    const bar = list.scrollbar()!
    await list.attributeOf(bar, 'data-orientation').should.equal('vertical')
    await list.attributeOf(bar, 'data-state').should.equal('visible')
    await list.styleOf(bar, 'position').should.equal('absolute')
    // along the end
    await list.styleOf(bar, 'right').should.equal('0px')
    await list.styleOf(bar, 'top').should.equal('0px')
    await list.attributeOf(list.thumb(), 'data-state').should.equal('visible')
    const track = bar.clientHeight - 2
    const share = viewport.clientHeight / viewport.scrollHeight
    // the thumb shows the share of the content in view
    await the(Math.round(list.thumbLength())).should.equal(Math.round(Math.max(track * share, 18)))

    await list.scrollTo({ top: list.maxScrollTop / 2 })
    // halfway down, halfway along
    await the(Math.round(list.thumbOffset())).should.equal(
      Math.round((track - list.thumbLength()) / 2),
    )
    await a11yAudit()
  })

  test('hover: the scrollbar shows while the pointer is over the area, and the hide delay after', async function () {
    await render(
      <template>
        <ScrollArea @name="hover" @scrollHideDelay={{50}} style={{AREA}} as |s|>
          <s.Viewport style="height: 100%">
            {{#each ITEMS as |item|}}<div style="height: 20px">{{item}}</div>{{/each}}
          </s.Viewport>
          <s.Scrollbar style={{BAR}} as |bar|><bar.Thumb style={{THUMB}} /></s.Scrollbar>
        </ScrollArea>
      </template>,
    )
    const area = new ScrollAreaHarness('hover')
    // hidden until the pointer comes
    await area.read('scrollbar').should.be.null()
    // it scrolls anyway
    await area.styleOf('viewport', 'overflow-y').should.equal('scroll')
    await area.hover()
    await area.read('isScrollbarVisible').should.be.true()
    await area.unhover()
    // gone once the delay is up
    await area.read('scrollbar').should.be.null()
    await a11yAudit()
  })

  test('hover and auto: no scrollbar when the content fits', async function () {
    await render(
      <template>
        <ScrollArea @name="fits" @type="auto" style={{AREA}} as |s|>
          <s.Viewport style="height: 100%"><div>Short</div></s.Viewport>
          <s.Scrollbar style={{BAR}} as |bar|><bar.Thumb style={{THUMB}} /></s.Scrollbar>
        </ScrollArea>
        <ScrollArea @name="long" @type="auto" style={{AREA}} as |s|>
          <s.Viewport style="height: 100%">
            {{#each ITEMS as |item|}}<div style="height: 20px">{{item}}</div>{{/each}}
          </s.Viewport>
          <s.Scrollbar style={{BAR}} as |bar|><bar.Thumb style={{THUMB}} /></s.Scrollbar>
        </ScrollArea>
      </template>,
    )
    const fits = new ScrollAreaHarness('fits')
    await fits.hover()
    await fits.read('scrollbar').should.be.null()
    // auto shows it without hover
    await new ScrollAreaHarness('long').read('isScrollbarVisible').should.be.true()
    await a11yAudit()
  })

  test('scroll: the scrollbar shows while scrolling, and goes once it stops', async function () {
    await render(
      <template>
        <ScrollArea @name="scroll" @type="scroll" @scrollHideDelay={{50}} style={{AREA}} as |s|>
          <s.Viewport style="height: 100%">
            {{#each ITEMS as |item|}}<div style="height: 20px">{{item}}</div>{{/each}}
          </s.Viewport>
          <s.Scrollbar style={{BAR}} as |bar|><bar.Thumb style={{THUMB}} /></s.Scrollbar>
        </ScrollArea>
      </template>,
    )
    const area = new ScrollAreaHarness('scroll')
    await area.read('scrollbar').should.be.null()
    area.viewport.scrollTop = 100
    await new Promise(resolve => requestAnimationFrame(resolve))
    // shown while scrolling
    await area.read('isScrollbarVisible').should.be.true()
    await settled()
    // hidden after the scroll ends and the delay
    await area.read('scrollbar').should.be.null()
    await a11yAudit()
  })

  test('the thumb drags, the track jumps, and the wheel over the scrollbar scrolls', async function () {
    await render(
      <template>
        <ScrollArea @name="drag" @type="always" style={{AREA}} as |s|>
          <s.Viewport style="height: 100%">
            {{#each ITEMS as |item|}}<div style="height: 20px">{{item}}</div>{{/each}}
          </s.Viewport>
          <s.Scrollbar style={{BAR}} as |bar|><bar.Thumb style={{THUMB}} /></s.Scrollbar>
        </ScrollArea>
      </template>,
    )
    const area = new ScrollAreaHarness('drag')
    const track = area.scrollbar()!.clientHeight - 2
    await area.dragThumb('vertical', 20)
    // the content moves as far as the thumb, in proportion
    await the(Math.round(area.scrollTop)).should.equal(
      Math.round((20 / (track - area.thumbLength())) * area.maxScrollTop),
    )
    await area.pressTrack('vertical', 1)
    // pressed at the end: scrolled to the end
    await area.read('scrollTop').should.equal(area.maxScrollTop)
    await area.scrollTo({ top: 0 })
    // the page doesn't scroll
    await area.read('wheel', 'vertical', 60).should.be.true()
    await area.read('scrollTop').should.equal(60)
    await a11yAudit()
  })

  test('two scrollbars and the corner between them', async function () {
    await render(
      <template>
        <ScrollArea @name="both" @type="always" style={{AREA}} as |s|>
          <s.Viewport style="height: 100%">
            <div style="width: 600px">
              {{#each ITEMS as |item|}}<div style="height: 20px">{{item}}</div>{{/each}}
            </div>
          </s.Viewport>
          <s.Scrollbar style={{BAR}} as |bar|><bar.Thumb style={{THUMB}} /></s.Scrollbar>
          <s.Scrollbar @orientation="horizontal" style={{HBAR}} as |bar|>
            <bar.Thumb style={{THUMB}} />
          </s.Scrollbar>
          <s.Corner />
        </ScrollArea>
      </template>,
    )
    const area = new ScrollAreaHarness('both')
    await area.styleOf('viewport', 'overflow-x').should.equal('scroll')
    await area.read('isScrollbarVisible', 'horizontal').should.be.true()
    // the corner is there
    await area.locate('corner').should.not.be.absent()
    const corner = area.corner!
    const vertical = area.scrollbar('vertical')!
    const horizontal = area.scrollbar('horizontal')!
    // the vertical scrollbar's width
    await the(corner.offsetWidth).should.equal(vertical.offsetWidth)
    await the(corner.offsetHeight).should.equal(horizontal.offsetHeight)
    // the vertical scrollbar stops at the corner
    await the(vertical.offsetHeight).should.equal(
      area.element.clientHeight - horizontal.offsetHeight,
    )
    // and the horizontal one
    await the(horizontal.offsetWidth).should.equal(area.element.clientWidth - vertical.offsetWidth)
    await area.scrollTo({ left: 200 })
    await area.read('thumbOffset', 'horizontal').should.be.above(0)
    await a11yAudit()
  })

  test('right to left, the vertical scrollbar is on the left, and the horizontal thumb starts on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <ScrollArea @name="rtl" @type="always" style={{AREA}} as |s|>
            <s.Viewport style="height: 100%">
              <div style="width: 600px">
                {{#each ITEMS as |item|}}<div style="height: 20px">{{item}}</div>{{/each}}
              </div>
            </s.Viewport>
            <s.Scrollbar style={{BAR}} as |bar|><bar.Thumb style={{THUMB}} /></s.Scrollbar>
            <s.Scrollbar @orientation="horizontal" style={{HBAR}} as |bar|>
              <bar.Thumb style={{THUMB}} />
            </s.Scrollbar>
          </ScrollArea>
        </DirectionProvider>
      </template>,
    )
    const area = new ScrollAreaHarness('rtl')
    // on the left
    await area.styleOf(area.scrollbar('vertical'), 'left').should.equal('0px')
    const bar = area.scrollbar('horizontal')!
    const track = bar.clientWidth - 2
    const length = area.thumbLength('horizontal')
    // scrolled to the start, which is the right
    await the(Math.round(area.thumbOffset('horizontal'))).should.equal(Math.round(track - length))
    await area.scrollTo({ left: -area.maxScrollLeft })
    // and the end is on the left
    await the(Math.round(area.thumbOffset('horizontal'))).should.equal(0)
    await a11yAudit()
  })

  test('a scrollbar on its own finds its area, from inside the viewport', async function () {
    class State {
      @tracked type: ScrollAreaType = 'always'
    }
    const state = new State()
    await render(
      <template>
        <ScrollArea @name="own" @type={{state.type}} style={{AREA}} as |s|>
          <s.Viewport style="height: 100%">
            <div style="width: 600px; height: 20px">Wide</div>
            <ScrollAreaScrollbar @orientation="horizontal" style={{HBAR}}>
              <ScrollAreaThumb style={{THUMB}} />
            </ScrollAreaScrollbar>
          </s.Viewport>
        </ScrollArea>
      </template>,
    )
    const area = new ScrollAreaHarness('own')
    await area.read('isScrollbarVisible', 'horizontal').should.be.true()
    await area.styleOf('viewport', 'overflow-y').should.equal('hidden')
    const bar = area.scrollbar('horizontal')!
    // placed against the area, not the content
    await the(bar.offsetParent).should.equal(area.element)
    // at its bottom
    await the(bar.offsetTop + bar.offsetHeight).should.equal(area.element.clientHeight)
    await a11yAudit()
  })

  test('the thumb math, as Radix has it', async function () {
    const sizes = {
      content: 400,
      viewport: 100,
      scrollbar: { size: 100, paddingStart: 1, paddingEnd: 1 },
    }
    // a quarter of the track
    await the(thumbSize(sizes)).should.equal(24.5)
    // never smaller than 18px
    await the(thumbSize({ ...sizes, content: 10000 })).should.equal(18)
    await the(thumbOffset(0, sizes)).should.equal(0)
    // at the end of the track
    await the(thumbOffset(300, sizes)).should.equal(98 - 24.5)
    // the thumb centred at the start
    await the(scrollFromPointer(1 + 24.5 / 2, 0, sizes)).should.equal(0)
    // right to left, scrolling is negative, and the thumb moves left from the right
    await the(thumbOffset(-300, sizes, 'rtl')).should.equal(-(98 - 24.5))
  })
})

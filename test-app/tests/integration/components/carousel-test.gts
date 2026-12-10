import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { fn, hash } from '@ember/helper'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ArrowLeft, ChevronLeft, ChevronRight } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Card, Icon } from '@ember-joinery/ember'
import { ButtonHarness, IconHarness, pressKey, the } from '@ember-joinery/test-support'
import { Carousel, embla, type CarouselApi, type CarouselPlugin } from '@ember-joinery/carousel'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { CarouselHarness, DrawnIcon } from 'test-app/tests/helpers/harnesses/components/carousel'

const SLIDES = [1, 2, 3, 4, 5]
const THREE = [1, 2, 3]

/** The tracked state a test changes between renders. */
class State {
  @tracked loop = false
  @tracked count = 3
  @tracked dir: 'ltr' | 'rtl' = 'ltr'
  @tracked plugins: CarouselPlugin[] = []
  api: CarouselApi | undefined
  setApi = (api: CarouselApi) => (this.api = api)
  get slides(): number[] {
    return Array.from({ length: this.count }, (_, index) => index + 1)
  }
}

/** A plugin that records what Embla does with it. */
function recordingPlugin(name = 'recorder') {
  const calls: string[] = []
  const plugin: CarouselPlugin & { calls: string[]; api?: CarouselApi } = {
    name,
    options: { active: true },
    calls,
    init(api) {
      plugin.api = api
      calls.push('init')
    },
    destroy() {
      calls.push('destroy')
    },
  }
  return plugin
}

/** The drawing of a lucide icon: its paths' `d`. */
const pathsOf = (icon: unknown) =>
  ((icon as [string, object, [string, { d?: string }][]])[2] ?? []).map(([, { d }]) => d ?? null)

module('Integration | components | carousel', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Carousel style="width: 320px; margin: 0 64px" as |c|>
          <c.Content>
            {{#each SLIDES as |n|}}
              <c.Item>Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness()

    await carousel.tagNameOf().should.equal('div')
    await carousel.classesOf().should.include('jn-carousel')
    await carousel.attributeOf('element', 'role').should.equal('region')
    await carousel.attributeOf('element', 'aria-roledescription').should.equal('carousel')
    await carousel.attributeOf('element', 'data-slot').should.equal('carousel')
    await carousel.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await carousel.attributeOf('element', 'data-test-jn').should.equal('carousel')
    await carousel.classesOf('content').should.include('jn-carousel-content')
    await carousel.attributeOf('content', 'data-slot').should.equal('carousel-content')
    await carousel.attributeOf('content', 'id').should.match(/^jn-\d+-content$/)
    await carousel.classesOf('container').should.include('jn-carousel-container')
    await carousel.attributeOf('container', 'data-orientation').should.equal('horizontal')
    // upstream gives the row no slot
    await carousel.attributeOf('container', 'data-slot').should.be.null()
    // the row is inside
    await the(carousel.container.parentElement).should.equal(carousel.content)
    await carousel.read('slideCount').should.equal(5)
    for (const slide of carousel.slides) {
      await carousel.classesOf(slide).should.include('jn-carousel-item')
      await carousel.attributeOf(slide, 'role').should.equal('group')
      await carousel.attributeOf(slide, 'aria-roledescription').should.equal('slide')
      await carousel.attributeOf(slide, 'data-slot').should.equal('carousel-item')
      await carousel.attributeOf(slide, 'data-orientation').should.equal('horizontal')
      await the(slide.parentElement).should.equal(carousel.container)
    }

    const previous = carousel.find(ButtonHarness, { index: 0 })
    const next = carousel.find(ButtonHarness, { index: 1 })
    // each button is a Button
    await the<Element | null>(previous.element).should.equal(carousel.previous)
    await the<Element | null>(next.element).should.equal(carousel.next)
    for (const [button, step] of [
      [previous, 'previous'],
      [next, 'next'],
    ] as const) {
      await button.tagNameOf().should.equal('button')
      await button.attributeOf('element', 'type').should.equal('button')
      await button.classesOf().should.include('jn-button')
      await button.classesOf().should.include('jn-button-variant-outline')
      await button.classesOf().should.include('jn-button-size-icon-sm')
      await button.classesOf().should.include(`jn-carousel-${step}`)
      await button.attributeOf('element', 'data-slot').should.equal(`carousel-${step}`)
      await button.attributeOf('element', 'data-orientation').should.equal('horizontal')
      await button.attributeOf('element', 'aria-controls').should.equal(carousel.content.id)
      await button.read('variant').should.equal('outline')
      await button.read('size').should.equal('icon-sm')
      const icon = button.find(DrawnIcon)
      await icon.classesOf().should.include('jn-rtl-flip')
      const chevron = pathsOf(step === 'previous' ? ChevronLeft : ChevronRight)
      // lucide’s chevron
      await icon.read('paths').should.eql(chevron)
    }
    // a visually hidden name, as upstream
    await previous.read('label').should.equal('Previous slide')
    await next.read('label').should.equal('Next slide')
    await a11yAudit()
  })

  test('the style sheet lays it out as upstream does', async function () {
    await render(
      <template>
        <Carousel style="width: 320px; margin: 0 64px" as |c|>
          <c.Content>
            {{#each SLIDES as |n|}}
              <c.Item><div style="height: 100px">Slide {{n}}</div></c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness()
    // relative
    await carousel.styleOf('element', 'position').should.equal('relative')
    // overflow-hidden
    await carousel.styleOf('content', 'overflow').should.equal('hidden')
    // flex
    await carousel.styleOf('container', 'display').should.equal('flex')
    await carousel.styleOf('container', 'flex-direction').should.equal('row')
    // -ml-4, as -ms-4
    await carousel.styleOf('container', 'margin-left').should.equal('-16px')
    const slide = carousel.slides[0]!
    // basis-full
    await carousel.styleOf(slide, 'flex-basis').should.equal('100%')
    // shrink-0
    await carousel.styleOf(slide, 'flex-shrink').should.equal('0')
    // grow-0
    await carousel.styleOf(slide, 'flex-grow').should.equal('0')
    // min-w-0
    await carousel.styleOf(slide, 'min-width').should.equal('0px')
    // pl-4, as ps-4
    await carousel.styleOf(slide, 'padding-left').should.equal('16px')
    // the content and the negative margin
    await the(slide.offsetWidth).should.equal(336)

    // absolute
    await carousel.styleOf('previous', 'position').should.equal('absolute')
    // -left-12, as -start-12
    await carousel.styleOf('previous', 'left').should.equal('-48px')
    await carousel.styleOf('previous', 'touch-action').should.equal('manipulation')
    // icon-sm
    await carousel.styleOf('previous', 'width').should.equal('28px')
    const radius = parseFloat(await carousel.styleOf('previous', 'border-top-left-radius'))
    // rounded-full, from the style sheet
    await the(radius).should.be.above(1000)
    // -right-12, as -end-12
    await carousel.styleOf('next', 'right').should.equal('-48px')
    const box = await carousel.boxOf()
    const button = await carousel.boxOf('previous')
    const offCentre = Math.abs(button.top + button.height / 2 - (box.top + box.height / 2))
    // centred beside the slides (inset-y-0 my-auto)
    await the(offCentre).should.be.below(1)
    await a11yAudit()
  })

  test('the buttons move between the slides, and stop at either end', async function () {
    await render(
      <template>
        <Carousel style="width: 320px; margin: 0 64px" as |c|>
          <c.Content>
            {{#each THREE as |n|}}
              <c.Item>Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness()
    await settled()
    // the first slide
    await carousel.read('slidesInView').should.eql([0])
    // nothing before the first
    await carousel.read('canScrollPrev').should.be.false()
    await carousel.read('canScrollNext').should.be.true()

    await carousel.scrollNext()
    await carousel.read('slidesInView').should.eql([1])
    await carousel.read('canScrollPrev').should.be.true()
    await carousel.scrollNext()
    // the last slide
    await carousel.read('slidesInView').should.eql([2])
    // nothing after the last
    await carousel.read('canScrollNext').should.be.false()
    await the(carousel.next!.disabled).should.be.true()

    await carousel.scrollPrev()
    await carousel.read('slidesInView').should.eql([1])
    await carousel.read('currentSlide').should.equal(1)
    await a11yAudit()
  })

  test('the slides are named by their place, unless they have names of their own', async function () {
    const ordinal = (index: number, count: number) => `Photo ${index} of ${count}`
    await render(
      <template>
        <Carousel @name="default" aria-label="default" style="width: 320px" as |c|>
          <c.Content>
            {{#each THREE as |n|}}
              <c.Item>Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
        </Carousel>
        <Carousel
          @name="custom"
          aria-label="custom"
          @slideLabel={{ordinal}}
          style="width: 320px"
          as |c|
        >
          <c.Content>
            <c.Item>One</c.Item>
            <c.Item aria-label="The second">Two</c.Item>
            <c.Item aria-labelledby="third">
              <span id="third">Three</span>
            </c.Item>
          </c.Content>
        </Carousel>
      </template>,
    )
    await new CarouselHarness('default')
      .read('slideLabels')
      .should.eql(['1 of 3', '2 of 3', '3 of 3'])
    const custom = new CarouselHarness('custom')
    await custom.read('slideLabels').should.eql(['Photo 1 of 3', 'The second', ''])
    // labelled by its own text
    await custom.attributeOf(custom.slides[2]!, 'aria-label').should.be.null()
    await a11yAudit()
  })

  test('the labels follow slides added and removed', async function () {
    const state = new State()
    await render(
      <template>
        <Carousel style="width: 320px" as |c|>
          <c.Content>
            {{#each state.slides as |n|}}
              <c.Item>Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness()
    await carousel.read('slideLabels').should.eql(['1 of 3', '2 of 3', '3 of 3'])
    state.count = 4
    await settled()
    await carousel.read('slideLabels').should.eql(['1 of 4', '2 of 4', '3 of 4', '4 of 4'])
    state.count = 2
    await settled()
    await carousel.read('slideLabels').should.eql(['1 of 2', '2 of 2'])
    await a11yAudit()
  })

  test('the arrow keys move between the slides from anywhere inside', async function () {
    await render(
      <template>
        <Carousel style="width: 320px; margin: 0 64px" as |c|>
          <c.Content>
            {{#each THREE as |n|}}
              <c.Item>
                <a href="/slides/{{n}}">Slide {{n}}</a>
                <input aria-label="Caption {{n}}" />
              </c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness()
    // the carousel takes the key
    await the(await carousel.press('ArrowRight')).should.be.true()
    // focus starts on a button, as after tabbing in
    await carousel.isFocusedAt('next').should.be.true()
    await carousel.read('slidesInView').should.eql([1])
    await carousel.press('ArrowRight')
    await carousel.read('slidesInView').should.eql([2])
    await carousel.press('ArrowLeft')
    await carousel.read('slidesInView').should.eql([1])

    await carousel.locate(carousel.linkIn(1)).focus()
    // from a link in a slide too
    await the(await pressKey('ArrowLeft')).should.be.true()
    await carousel.read('slidesInView').should.eql([0])

    await carousel.locate(carousel.captionIn(0)).focus()
    // a text field keeps its arrow keys
    await the(await pressKey('ArrowRight')).should.be.false()
    await carousel.read('slidesInView').should.eql([0])
    // not the up and down arrows, horizontally
    await the(await carousel.press('ArrowDown')).should.be.false()
    await a11yAudit()
  })

  test('tabbing to what is in a slide brings that slide into view', async function () {
    await render(
      <template>
        <Carousel style="width: 320px; margin: 0 64px" as |c|>
          <c.Content>
            {{#each THREE as |n|}}
              <c.Item><a href="/slides/{{n}}">Slide {{n}}</a></c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness()
    const link = carousel.linkIn(2)
    // Embla follows focus that comes from the Tab key, as a browser moves it: the key, then the
    // focus at once (the test helpers' tab() settles in between, which is too late for it).
    document.activeElement!.dispatchEvent(
      new KeyboardEvent('keydown', { key: 'Tab', code: 'Tab', bubbles: true }),
    )
    link.focus()
    await settled()
    await carousel.isFocusedAt(link).should.be.true()
    // Embla scrolls to the focused slide
    await carousel.read('slidesInView').should.eql([2])
    // and the viewport doesn’t scroll itself
    await the(carousel.content.scrollLeft).should.equal(0)
    // the buttons follow
    await carousel.read('canScrollNext').should.be.false()
    await a11yAudit()
  })

  test('right to left, the slides run from the right and the arrows flip', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Carousel style="width: 320px; margin: 0 64px" as |c|>
            <c.Content>
              {{#each THREE as |n|}}
                <c.Item><div style="height: 80px">Slide {{n}}</div></c.Item>
              {{/each}}
            </c.Content>
            <c.Previous />
            <c.Next />
          </Carousel>
        </DirectionProvider>
      </template>,
    )
    const carousel = new CarouselHarness()
    await carousel.read('direction').should.equal('rtl')
    const [first, second] = carousel.slides
    // the second slide waits on the left
    await the((await carousel.boxOf(second!)).left).should.be.below(
      (await carousel.boxOf(first!)).left,
    )
    await carousel.read('slidesInView').should.eql([0])
    // -ms-4
    await carousel.styleOf('container', 'margin-right').should.equal('-16px')
    // ps-4
    await carousel.styleOf(first!, 'padding-right').should.equal('16px')
    const content = await carousel.boxOf('content')
    // the previous button is on the right
    await the((await carousel.boxOf('previous')).left).should.be.above(content.right - 1)
    // the next one on the left
    await the((await carousel.boxOf('next')).right).should.be.below(content.left + 1)
    const arrow = new ButtonHarness({ index: 0 }).find(IconHarness)
    // its chevron points right
    await arrow.styleOf('element', 'rotate').should.equal('180deg')

    await carousel.press('ArrowLeft')
    // the left arrow goes on
    await carousel.read('slidesInView').should.eql([1])
    await carousel.press('ArrowRight')
    // the right arrow goes back
    await carousel.read('slidesInView').should.eql([0])
    await carousel.scrollNext()
    await carousel.read('slidesInView').should.eql([1])
    await a11yAudit()
  })

  test('it follows a change of direction in place', async function () {
    const state = new State()
    await render(
      <template>
        <div dir={{state.dir}}>
          <Carousel style="width: 320px" as |c|>
            <c.Content>
              {{#each THREE as |n|}}
                <c.Item><div style="height: 80px">Slide {{n}}</div></c.Item>
              {{/each}}
            </c.Content>
            <c.Next />
          </Carousel>
        </div>
      </template>,
    )
    const carousel = new CarouselHarness()
    await carousel.scrollNext()
    await carousel.read('slidesInView').should.eql([1])
    const [first, second] = carousel.slides
    const left = async (slide: HTMLElement) => (await carousel.boxOf(slide)).left
    // left to right
    await the(await left(second!)).should.be.above(await left(first!))

    state.dir = 'rtl'
    await settled()
    await carousel.read('direction').should.equal('rtl')
    // the slides now run from the right
    await the(await left(second!)).should.be.below(await left(first!))
    // and keep their place
    await carousel.read('slidesInView').should.eql([1])
    await a11yAudit()
  })

  test('vertically, the slides stack and the buttons go above and below', async function () {
    await render(
      <template>
        <Carousel
          @orientation="vertical"
          @opts={{hash align="start"}}
          style="width: 320px; margin: 64px 0"
          as |c|
        >
          <c.Content style="height: 200px">
            {{#each SLIDES as |n|}}
              <c.Item style="flex-basis: 50%">Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness()
    await carousel.read('orientation').should.equal('vertical')
    await carousel.attributeOf('element', 'data-orientation').should.equal('vertical')
    // flex-col
    await carousel.styleOf('container', 'flex-direction').should.equal('column')
    // -mt-4
    await carousel.styleOf('container', 'margin-top').should.equal('-16px')
    await carousel.styleOf('container', 'margin-left').should.equal('0px')
    // pt-4
    await carousel.styleOf(carousel.slides[0]!, 'padding-top').should.equal('16px')
    await carousel.styleOf(carousel.slides[0]!, 'padding-left').should.equal('0px')
    // two at a time, as basis-1/2
    await carousel.read('slidesInView').should.eql([0, 1])

    // -top-12
    await carousel.styleOf('previous', 'top').should.equal('-48px')
    // rotate-90
    await carousel.styleOf('previous', 'rotate').should.equal('90deg')
    // -bottom-12
    await carousel.styleOf('next', 'bottom').should.equal('-48px')
    const content = await carousel.boxOf('content')
    // previous above
    await the((await carousel.boxOf('previous')).top).should.be.below(content.top)
    await the((await carousel.boxOf('next')).top).should.be.above(content.bottom - 1)
    const box = await carousel.boxOf()
    const button = await carousel.boxOf('previous')
    const offCentre = Math.abs(button.left + button.width / 2 - (box.left + box.width / 2))
    // centred (left-1/2 -translate-x-1/2)
    await the(offCentre).should.be.below(1)

    await carousel.press('ArrowDown')
    // the down arrow goes on
    await carousel.read('slidesInView').should.eql([1, 2])
    await carousel.press('ArrowUp')
    await carousel.read('slidesInView').should.eql([0, 1])
    await carousel.press('ArrowRight')
    // and the right arrow, as upstream
    await carousel.read('slidesInView').should.eql([1, 2])
    await carousel.scrollNext()
    await carousel.scrollNext()
    await carousel.read('slidesInView').should.eql([3, 4])
    await carousel.read('canScrollNext').should.be.false()
    await a11yAudit()
  })

  test('a swipe drags the slides along', async function () {
    await render(
      <template>
        <Carousel @name="across" aria-label="across" style="width: 320px; margin: 0 64px" as |c|>
          <c.Content>
            {{#each THREE as |n|}}
              <c.Item><div style="height: 80px">Slide {{n}}</div></c.Item>
            {{/each}}
          </c.Content>
        </Carousel>
        <Carousel
          @name="down"
          aria-label="down"
          @orientation="vertical"
          style="width: 320px"
          as |c|
        >
          <c.Content style="height: 120px">
            {{#each THREE as |n|}}
              <c.Item>Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
        </Carousel>
        <DirectionProvider @dir="rtl">
          <Carousel @name="rtl" aria-label="rtl" style="width: 320px" as |c|>
            <c.Content>
              {{#each THREE as |n|}}
                <c.Item><div style="height: 80px">Slide {{n}}</div></c.Item>
              {{/each}}
            </c.Content>
          </Carousel>
        </DirectionProvider>
      </template>,
    )
    for (const name of ['across', 'down', 'rtl']) {
      const carousel = new CarouselHarness(name)
      await carousel.swipe('next')
      // swiped on, for each carousel
      await carousel.read('slidesInView').should.eql([1])
      await carousel.swipe('previous')
      // and back
      await carousel.read('slidesInView').should.eql([0])
    }
    await a11yAudit()
  })

  test('@opts go to Embla: align, loop and the first slide', async function () {
    await render(
      <template>
        <Carousel
          @name="loop"
          aria-label="loop"
          @opts={{hash loop=true}}
          style="width: 320px"
          as |c|
        >
          <c.Content>
            {{#each THREE as |n|}}
              <c.Item>Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
        <Carousel
          @name="start"
          aria-label="start"
          @opts={{hash startIndex=2}}
          style="width: 320px"
          as |c|
        >
          <c.Content>
            {{#each THREE as |n|}}
              <c.Item>Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
        <Carousel
          @name="align"
          aria-label="align"
          @opts={{hash align="start"}}
          style="width: 320px"
          as |c|
        >
          <c.Content>
            {{#each SLIDES as |n|}}
              <c.Item style="flex-basis: 33.3333%">Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
      </template>,
    )
    const loop = new CarouselHarness('loop')
    // a loop goes back from the first slide
    await loop.read('canScrollPrev').should.be.true()
    await loop.scrollPrev()
    // to the last
    await loop.read('slidesInView').should.eql([2])

    const start = new CarouselHarness('start')
    // startIndex
    await start.read('slidesInView').should.eql([2])
    await start.read('canScrollNext').should.be.false()

    const align = new CarouselHarness('align')
    // three at a time from the start
    await align.read('slidesInView').should.eql([0, 1, 2])
    await align.scrollNext()
    await align.read('slidesInView').should.eql([1, 2, 3])
    await align.scrollNext()
    await align.read('slidesInView').should.eql([2, 3, 4])
    // the snaps stop where the last slide shows
    await align.read('canScrollNext').should.be.false()
    await a11yAudit()
  })

  test('changing @opts reinitializes it in place', async function () {
    const state = new State()
    await render(
      <template>
        <Carousel
          @opts={{hash loop=state.loop}}
          @setApi={{state.setApi}}
          style="width: 320px"
          as |c|
        >
          <c.Content>
            {{#each THREE as |n|}}
              <c.Item>Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness()
    const api = state.api!
    await carousel.scrollNext()
    await carousel.scrollNext()
    await carousel.read('canScrollNext').should.be.false()
    state.loop = true
    await settled()
    // the same carousel
    await the(state.api).should.equal(api)
    // where it was
    await carousel.read('slidesInView').should.eql([2])
    // and now it loops
    await carousel.read('canScrollNext').should.be.true()
    await rerender()
    await the(state.api).should.equal(api)
    await a11yAudit()
  })

  test('@setApi hands over Embla, to drive it and hear its events', async function () {
    const state = new State()
    const selected: number[] = []
    await render(
      <template>
        <Carousel @setApi={{state.setApi}} style="width: 320px" as |c|>
          <c.Content>
            {{#each SLIDES as |n|}}
              <c.Item>Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness()
    const api = state.api!
    // the API, once the carousel exists
    await the(Boolean(api)).should.be.true()
    await the(api.scrollSnapList().length).should.equal(5)
    // Embla’s viewport is the content
    await the(api.rootNode()).should.equal(carousel.content)
    await the(api.containerNode()).should.equal(carousel.container)
    await the(api.slideNodes()).should.eql(carousel.slides)
    api.on('select', () => selected.push(api.selectedScrollSnap()))

    api.scrollTo(3)
    await settled()
    await carousel.read('slidesInView').should.eql([3])
    // the buttons follow
    await carousel.read('canScrollPrev').should.be.true()
    await carousel.scrollNext()
    await the(selected).should.eql([3, 4])
    await carousel.read('canScrollNext').should.be.false()
    await a11yAudit()
  })

  test('it yields its state and actions, as upstream’s useCarousel()', async function () {
    await render(
      <template>
        <Carousel style="width: 320px" as |c|>
          <c.Content>
            {{#each THREE as |n|}}
              <c.Item>Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
          <p data-test-state>
            {{c.orientation}}
            {{if c.canScrollPrev "back"}}
            {{if c.canScrollNext "on"}}
            {{if c.api "api"}}
          </p>
          <button type="button" data-test-on {{on "click" c.scrollNext}}>On</button>
          <button type="button" data-test-back {{on "click" c.scrollPrev}}>Back</button>
          <button type="button" data-test-last {{on "click" (fn c.scrollTo 2)}}>Last</button>
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness()
    const yielded = new FixtureHarness('state')
    const press = (id: string) => new FixtureHarness(id).locate().click()
    await yielded.textOf().should.equal('horizontal on api')
    await press('on')
    await carousel.read('slidesInView').should.eql([1])
    await yielded.textOf().should.equal('horizontal back on api')
    await press('last')
    await carousel.read('slidesInView').should.eql([2])
    await yielded.textOf().should.equal('horizontal back api')
    await press('back')
    await carousel.read('slidesInView').should.eql([1])
    await a11yAudit()
  })

  test('@plugins go to Embla, and a change of plugins reinitializes it', async function () {
    const state = new State()
    const first = recordingPlugin('first')
    const second = recordingPlugin('second')
    state.plugins = [first]
    await render(
      <template>
        <Carousel @plugins={{state.plugins}} style="width: 320px" as |c|>
          <c.Content>
            {{#each THREE as |n|}}
              <c.Item>Slide {{n}}</c.Item>
            {{/each}}
          </c.Content>
        </Carousel>
      </template>,
    )
    await the(first.calls).should.eql(['init'])
    await the(Boolean(first.api)).should.be.true()
    state.plugins = [first]
    await settled()
    // the same plugins change nothing
    await the(first.calls).should.eql(['init'])
    state.plugins = [first, second]
    await settled()
    await the(first.calls).should.eql(['init', 'destroy', 'init'])
    await the(second.calls).should.eql(['init'])
    await a11yAudit()
  })

  test('@as, and attributes and classes on every part', async function () {
    await render(
      <template>
        <Carousel @as="section" @name="list" aria-label="Featured" class="mine" as |c|>
          <c.Content @as="section" class="row" data-test-row>
            <c.Item @as="section" class="slide" data-test-slide>One</c.Item>
            <c.Item @as="section">Two</c.Item>
          </c.Content>
          <c.Previous class="back" @variant="ghost" @size="icon" @label="Back" @name="back" />
          <c.Next @icon={{ArrowLeft}} @label="On" />
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness('list')
    await carousel.tagNameOf().should.equal('section')
    await carousel.classesOf().should.include('jn-carousel')
    await carousel.classesOf().should.include('mine')
    await carousel.read('label').should.equal('Featured')
    await carousel.read('roleDescription').should.equal('carousel')
    await carousel.tagNameOf('container').should.equal('section')
    await carousel.classesOf('container').should.include('row')
    await carousel.attributeOf('container', 'data-test-row').should.not.be.null()
    await carousel.tagNameOf(carousel.slides[0]!).should.equal('section')
    await carousel.classesOf(carousel.slides[0]!).should.include('slide')
    await carousel.classesOf(carousel.slides[0]!).should.include('jn-carousel-item')
    await carousel.read('slideTexts').should.eql(['One', 'Two'])
    const back = new ButtonHarness('back')
    await back.read('variant').should.equal('ghost')
    await back.read('size').should.equal('icon')
    await back.read('label').should.equal('Back')
    await back.classesOf().should.include('back')
    await back.classesOf().should.include('jn-carousel-previous')
    const on = carousel.find(ButtonHarness, { index: 1 })
    await on.read('label').should.equal('On')
    // its own icon
    await on.find(DrawnIcon).read('paths').should.eql(pathsOf(ArrowLeft))
    await a11yAudit()
  })

  test('the part modifiers render what the parts do, on elements of your own', async function () {
    await render(
      <template>
        <Carousel @name="parts" aria-label="Parts" style="width: 320px" as |c|>
          <c.Content>
            <c.Item @as="section" data-case>One</c.Item>
            <c.Item @as="section">Two</c.Item>
          </c.Content>
          <c.Previous data-case />
          <c.Next data-case />
        </Carousel>
        <Carousel @name="mine" aria-label="Mine" style="width: 320px" as |c|>
          <c.Content>
            <section {{c.item}}>One</section>
            <section {{c.item}}>Two</section>
          </c.Content>
          <button type="button" {{c.previous}}>
            <Icon @icon={{ArrowLeft}} class="jn-rtl-flip" />
            Back
          </button>
          <button type="button" {{c.next}}>On</button>
        </Carousel>
      </template>,
    )
    const parts = new CarouselHarness('parts')
    const mine = new CarouselHarness('mine')
    const same = async (a: Element, b: Element) => {
      const { attributes: theirs, classes } = rendering(a)
      const { attributes: ours, classes: ourClasses } = rendering(b)
      delete theirs['aria-controls']
      delete ours['aria-controls']
      // the same classes
      await the(ourClasses).should.eql(classes)
      // the same attributes
      await the(ours).should.eql(theirs)
    }
    // the item
    await same(parts.slides[1]!, mine.slides[1]!)
    // the previous button
    await same(parts.previous!, mine.previous!)
    // the next button
    await same(parts.next!, mine.next!)
    await mine.attributeOf('previous', 'aria-controls').should.equal(mine.content.id)
    await mine.read('slideLabels').should.eql(['1 of 2', '2 of 2'])

    await mine.read('canScrollPrev').should.be.false()
    await mine.scrollNext()
    // the modifier steps on a click
    await mine.read('slidesInView').should.eql([1])
    await mine.read('canScrollPrev').should.be.true()
    await mine.read('canScrollNext').should.be.false()
    await mine.scrollPrev()
    await mine.read('slidesInView').should.eql([0])
    await a11yAudit()
  })

  test('{{embla}} makes a carousel of markup of your own', async function () {
    const state = new State()
    await render(
      <template>
        <div
          style="width: 240px; overflow: hidden"
          data-test-viewport
          {{embla options=(hash loop=true) onInit=state.setApi}}
        >
          <div style="display: flex">
            {{#each THREE as |n|}}
              <div style="flex: 0 0 100%">Slide {{n}}</div>
            {{/each}}
          </div>
        </div>
      </template>,
    )
    const api = state.api!
    await the(Boolean(api)).should.be.true()
    await the(api.rootNode().hasAttribute('data-test-viewport')).should.be.true()
    await the(api.slideNodes().length).should.equal(3)
    // with its options
    await the(api.canScrollPrev()).should.be.true()
    api.scrollNext()
    await settled()
    await the(api.selectedScrollSnap()).should.equal(1)
    await a11yAudit()
  })

  test('it cleans up when it goes', async function () {
    const state = new State()
    state.count = 0
    await render(
      <template>
        {{#if state.count}}
          <Carousel @setApi={{state.setApi}} style="width: 320px" as |c|>
            <c.Content>
              <c.Item>One</c.Item>
              <c.Item>Two</c.Item>
            </c.Content>
            <c.Next />
          </Carousel>
        {{/if}}
      </template>,
    )
    state.count = 1
    await settled()
    const api = state.api!
    const events: string[] = []
    api.on('destroy', () => events.push('destroy'))
    api.scrollNext()
    state.count = 0
    await settled()
    // Embla is destroyed
    await the(events).should.eql(['destroy'])
    await new CarouselHarness().read('exists').should.be.false()
    await a11yAudit()
  })

  test('a Card in each slide, as upstream’s examples', async function () {
    await render(
      <template>
        <Carousel style="width: 320px; margin: 0 64px" as |c|>
          <c.Content>
            {{#each SLIDES as |n|}}
              <c.Item>
                <div style="padding: 4px">
                  <Card as |card|>
                    <card.Content>{{n}}</card.Content>
                  </Card>
                </div>
              </c.Item>
            {{/each}}
          </c.Content>
          <c.Previous />
          <c.Next />
        </Carousel>
      </template>,
    )
    const carousel = new CarouselHarness()
    await carousel.read('slideTexts').should.eql(['1', '2', '3', '4', '5'])
    await carousel.scrollNext()
    await the(carousel.slideTexts[carousel.currentSlide]).should.equal('2')
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ScrollArea, ScrollBar } from '@ember-joinery/ember'
import { ScrollAreaHarness, the } from '@ember-joinery/test-support'

const TAGS = Array.from({ length: 50 }).map((_, i, a) => `v1.2.0-beta.${a.length - i}`)

module('Integration | components | scroll-area', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's slots and classes on Joinery's scroll area", async function () {
    await render(
      <template>
        <ScrollArea @name="tags" style="height: 288px; width: 192px">
          <div style="padding: 16px">
            {{#each TAGS as |tag|}}<div>{{tag}}</div>{{/each}}
          </div>
        </ScrollArea>
      </template>,
    )
    const tags = new ScrollAreaHarness('tags')
    await tags.classesOf().should.include('jn-scroll-area')
    await tags.attributeOf('element', 'data-slot').should.equal('scroll-area')
    await tags.classesOf('viewport').should.include('jn-scroll-area-viewport')
    await tags.attributeOf('viewport', 'data-slot').should.equal('scroll-area-viewport')
    await tags.styleOf('element', 'position').should.equal('relative')
    // size-full
    await tags.styleOf('viewport', 'height').should.equal('288px')
    await tags.styleOf('viewport', 'overflow-y').should.equal('scroll')
    // the scrollbar waits for the pointer
    await tags.read('scrollbar').should.be.null()

    await tags.hover()
    const bar = tags.scrollbar()!
    await tags.classesOf(bar).should.include('jn-scroll-area-scrollbar')
    await tags.attributeOf(bar, 'data-slot').should.equal('scroll-area-scrollbar')
    await tags.attributeOf(bar, 'data-orientation').should.equal('vertical')
    await tags.classesOf(tags.thumb()!).should.include('jn-scroll-area-thumb')
    await tags.attributeOf(tags.thumb()!, 'data-slot').should.equal('scroll-area-thumb')
    await a11yAudit()
  })

  test('its style sheet draws the scrollbar: 10px wide, with a round thumb', async function () {
    await render(
      <template>
        <ScrollArea @name="tags" @type="always" style="height: 288px; width: 192px">
          {{#each TAGS as |tag|}}<div>{{tag}}</div>{{/each}}
        </ScrollArea>
      </template>,
    )
    const tags = new ScrollAreaHarness('tags')
    const bar = tags.scrollbar()
    // data-vertical:w-2.5
    await tags.styleOf(bar, 'width').should.equal('10px')
    // data-vertical:h-full
    await tags.styleOf(bar, 'height').should.equal('288px')
    await tags.styleOf(bar, 'display').should.equal('flex')
    // p-px
    await tags.styleOf(bar, 'padding-top').should.equal('1px')
    // data-vertical:border-s
    await tags.styleOf(bar, 'border-left-width').should.equal('1px')
    // transparent
    await tags.styleOf(bar, 'border-left-color').should.equal('rgba(0, 0, 0, 0)')
    await tags.styleOf(bar, 'touch-action').should.equal('none')
    const thumb = tags.thumb()
    // rounded-full
    await the(parseFloat(await tags.styleOf(thumb, 'border-top-left-radius'))).should.be.above(1000)
    // bg-border
    await tags.styleOf(thumb, 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    await tags.styleOf(thumb, 'position').should.equal('relative')
    await a11yAudit()
  })

  test('scrolling moves the thumb, and dragging the thumb scrolls', async function () {
    await render(
      <template>
        <ScrollArea @name="tags" @type="always" style="height: 288px; width: 192px">
          {{#each TAGS as |tag|}}<div style="height: 20px">{{tag}}</div>{{/each}}
        </ScrollArea>
      </template>,
    )
    const tags = new ScrollAreaHarness('tags')
    await tags.read('thumbOffset').should.equal(0)
    await tags.scrollTo({ top: tags.maxScrollTop })
    const track = tags.scrollbar()!.clientHeight - 2
    await the(Math.round(tags.thumbOffset())).should.equal(Math.round(track - tags.thumbLength()))
    await tags.dragThumb('vertical', -1000)
    // dragged back to the top
    await tags.read('scrollTop').should.equal(0)
    await a11yAudit()
  })

  test('a horizontal ScrollBar inside it scrolls across: 10px high, along the bottom', async function () {
    await render(
      <template>
        <ScrollArea @name="works" @type="always" style="width: 384px; white-space: nowrap">
          <div style="display: flex; width: max-content; gap: 16px; padding: 16px">
            {{#each TAGS as |tag|}}<span>{{tag}}</span>{{/each}}
          </div>
          <ScrollBar @orientation="horizontal" />
        </ScrollArea>
      </template>,
    )
    const works = new ScrollAreaHarness('works')
    await works.styleOf('viewport', 'overflow-x').should.equal('scroll')
    const bar = works.scrollbar('horizontal')!
    await works.attributeOf(bar, 'data-orientation').should.equal('horizontal')
    // data-horizontal:h-2.5
    await works.styleOf(bar, 'height').should.equal('10px')
    // data-horizontal:flex-col
    await works.styleOf(bar, 'flex-direction').should.equal('column')
    // data-horizontal:border-t
    await works.styleOf(bar, 'border-top-width').should.equal('1px')
    // at the bottom
    await the(bar.offsetTop + bar.offsetHeight).should.equal(works.element.clientHeight)
    await works.scrollTo({ left: 100 })
    // the thumb follows
    await works.read('thumbOffset', 'horizontal').should.be.above(0)
    await a11yAudit()
  })

  test('right to left, the scrollbar is on the left, with its border on its inline start', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <ScrollArea @name="tags" @type="always" style="height: 288px; width: 192px">
            <h4>العلامات</h4>
            {{#each TAGS as |tag|}}<div>{{tag}}</div>{{/each}}
          </ScrollArea>
        </DirectionProvider>
      </template>,
    )
    const tags = new ScrollAreaHarness('tags')
    const bar = tags.scrollbar()!
    // on the left
    await the(bar.offsetLeft).should.equal(0)
    // border-s is on the right, right to left
    await tags.styleOf(bar, 'border-right-width').should.equal('1px')
    await tags.styleOf(bar, 'border-left-width').should.equal('0px')
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { array } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Slider } from '@ember-joinery/ember'
import { SliderHarness, the } from '@ember-joinery/test-support'

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/** A colour, resolved by the browser, to compare two. */
function colour(value: string): string {
  const probe = document.createElement('span')
  probe.style.color = value
  document.body.append(probe)
  const resolved = getComputedStyle(probe).color
  probe.remove()
  return resolved
}

class Range {
  @tracked value = [25, 75]
  set = (value: number[]) => (this.value = value)
}

module('Integration | components | slider', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's track, range and a thumb per value", async function () {
    await render(<template><Slider @defaultValue={{array 25 50}} @name="price" /></template>)
    const slider = new SliderHarness('price')
    await slider.tagNameOf('element').should.equal('span')
    await slider.classesOf('element').should.include('jn-slider')
    await slider.attributeOf('element', 'data-slot').should.equal('slider')
    await slider.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await slider.classesOf(slider.part('track')).should.include('jn-slider-track')
    await slider.attributeOf(slider.part('track'), 'data-slot').should.equal('slider-track')
    await slider.classesOf(slider.part('range')).should.include('jn-slider-range')
    await slider.attributeOf(slider.part('range'), 'data-slot').should.equal('slider-range')
    await slider.attributeOf(slider.part('track'), 'data-orientation').should.equal('horizontal')
    await the(slider.thumbs.length).should.equal(2)
    for (const thumb of slider.thumbs) {
      await slider.classesOf(thumb).should.include('jn-slider-thumb')
      await slider.attributeOf(thumb, 'data-slot').should.equal('slider-thumb')
    }
    await slider.read('value').should.eql([25, 50])
    await slider.read('labels').should.eql(['Minimum', 'Maximum'])
    // upstream's default max
    await slider.read('max').should.equal(100)
    await a11yAudit()
  })

  test('its style sheet sizes and colours it, without Tailwind', async function () {
    await render(
      <template>
        <div style="width: 300px">
          <Slider @defaultValue={{array 50}} @name="volume" />
        </div>
      </template>,
    )
    const slider = new SliderHarness('volume')
    const root = getComputedStyle(slider.element)
    const track = getComputedStyle(slider.part('track'))
    const range = getComputedStyle(slider.part('range'))
    const thumb = getComputedStyle(slider.thumb())

    await the(root.display).should.equal('flex')
    await the(root.position).should.equal('relative')
    // w-full
    await the(root.width).should.equal('300px')
    await the(root.touchAction).should.equal('none')
    await the(root.userSelect).should.equal('none')
    // data-horizontal:h-1
    await the(track.height).should.equal('4px')
    // data-horizontal:w-full
    await the(track.width).should.equal('300px')
    // rounded-full
    await the(px(track.borderTopLeftRadius) > 1000).should.be.true()
    await the(track.overflow).should.equal('hidden')
    // bg-muted
    await the(track.backgroundColor).should.equal(colour('var(--muted)'))
    await the(range.position).should.equal('absolute')
    // data-horizontal:h-full
    await the(range.height).should.equal('4px')
    // to the thumb, halfway
    await the(range.width).should.equal('150px')
    // bg-primary
    await the(range.backgroundColor).should.equal(colour('var(--primary)'))
    // size-3
    await the(thumb.width).should.equal('12px')
    await the(thumb.height).should.equal('12px')
    await the(thumb.borderTopWidth).should.equal('1px')
    // border-ring
    await the(thumb.borderTopColor).should.equal(colour('var(--ring)'))
    // bg-white
    await the(thumb.backgroundColor).should.equal('rgb(255, 255, 255)')
    // rounded-full
    await the(px(thumb.borderTopLeftRadius) > 1000).should.be.true()
    await the(thumb.boxSizing).should.equal('border-box')
    await a11yAudit()
  })

  test('vertical: it stands at least 10rem tall, with the track down its middle', async function () {
    await render(
      <template>
        {{! h-full: as tall as its container, but no less than 10rem }}
        <div style="height: 40px">
          <Slider @defaultValue={{array 50}} @orientation="vertical" @name="level" />
        </div>
      </template>,
    )
    const slider = new SliderHarness('level')
    const root = getComputedStyle(slider.element)
    await slider.read('orientation').should.equal('vertical')
    // data-vertical:flex-col
    await the(root.flexDirection).should.equal('column')
    // data-vertical:min-h-40
    await the(root.minHeight).should.equal('160px')
    const track = getComputedStyle(slider.part('track'))
    // data-vertical:w-1
    await the(track.width).should.equal('4px')
    await the(px(track.height)).should.equal(160)
    // halfway up
    await the(getComputedStyle(slider.part('range')).height).should.equal('80px')
    await a11yAudit()
  })

  test('disabled: dimmed, and out of the tab order', async function () {
    await render(<template><Slider @defaultValue={{array 50}} @disabled={{true}} /></template>)
    const slider = new SliderHarness()
    await slider.read('isDisabled').should.be.true()
    // data-disabled:opacity-50
    await the(getComputedStyle(slider.element).opacity).should.equal('0.5')
    await slider.attributeOf(slider.thumb(), 'tabindex').should.be.null()
    await a11yAudit()
  })

  test('the keys, controlled', async function () {
    const range = new Range()
    await render(
      <template>
        <Slider @value={{range.value}} @onValueChange={{range.set}} @step={{5}} />
      </template>,
    )
    const slider = new SliderHarness()
    await slider.press('ArrowRight', { thumb: 0 })
    await the(range.value).should.eql([30, 75])
    await slider.press('End', { thumb: 1 })
    await slider.read('value').should.eql([30, 100])
    range.value = [0, 10]
    await settled()
    await slider.read('value').should.eql([0, 10])
    await a11yAudit()
  })

  test('RTL: the range fills from the right', async function () {
    await render(
      <template>
        <div style="width: 200px">
          <DirectionProvider @dir="rtl">
            <Slider @defaultValue={{array 25}} />
          </DirectionProvider>
        </div>
      </template>,
    )
    const slider = new SliderHarness()
    const range = getComputedStyle(slider.part('range'))
    // its start is the right
    await the(range.right).should.equal('0px')
    await the(range.width).should.equal('50px')
    const thumb = slider.thumb().parentElement!
    // a quarter in, less a quarter of its size
    await the(px(getComputedStyle(thumb).right)).should.equal(50 - 3)
    await slider.press('ArrowLeft')
    // the left arrow steps up
    await slider.read('value').should.eql([26])
    await a11yAudit()
  })
})

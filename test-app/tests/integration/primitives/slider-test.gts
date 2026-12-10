import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled, triggerKeyEvent } from '@ember/test-helpers'
import { array } from '@ember/helper'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Slider, defaultSliderThumbLabel } from '@ember-joinery/primitives/slider'
import { SliderHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/**
 * An unstyled slider with the shape upstream's styles give it: a 200px track, and 10px thumbs
 * placed against it. The primitive places the parts; this only gives them a size.
 */
const STYLE = `
  [data-case] { display: flex; position: relative; align-items: center; width: 200px; height: 20px; touch-action: none; }
  [data-case][data-orientation='vertical'] { flex-direction: column; width: 20px; height: 200px; }
  [data-case] [data-test-jn-part='track'] { position: relative; flex-grow: 1; align-self: stretch; }
  [data-case] [data-test-jn-part='range'] { position: absolute; top: 0; bottom: 0; background: black; }
  [data-case][data-orientation='vertical'] [data-test-jn-part='range'] { left: 0; right: 0; top: auto; bottom: auto; }
  [data-case] [data-test-jn-part='thumb'] { display: block; width: 10px; height: 10px; background: gray; }
  [data-case] output { position: absolute; top: 100%; }
`

class Values {
  @tracked value: number[] = [25, 75]
  changes: unknown[] = []
  commits: unknown[] = []
  change = (value: unknown) => {
    this.changes.push(value)
    if (Array.isArray(value)) this.value = value as number[]
  }
  commit = (value: unknown) => this.commits.push(value)
}

/**
 * Where an element sits along a slider, as shares of the slider's length from where its values
 * start (the left, the right in RTL, or the bottom). Shares, not pixels: the test container is
 * scaled to half size, and a share is the same either way.
 */
function along(element: Element, slider: Element) {
  const root = slider.getBoundingClientRect()
  const box = element.getBoundingClientRect()
  if (slider.getAttribute('data-orientation') === 'vertical') {
    const length = root.height
    return { start: (root.bottom - box.bottom) / length, size: box.height / length }
  }
  const length = root.width
  const rtl = getComputedStyle(slider).direction === 'rtl'
  const start = rtl ? root.right - box.right : box.left - root.left
  return { start: start / length, size: box.width / length }
}

/** Two shares, as near as layout rounding leaves them. */
function near(actual: number, expected: number): boolean {
  return Math.abs(actual - expected) < 0.01
}

module('Integration | primitives | slider', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a role="slider" thumb per value, with its value in ARIA', async function () {
    await render(
      <template>
        <style>
          {{STYLE}}
        </style>
        <Slider @defaultValue={{array 25 75}} @name="price" data-case as |s|>
          <s.Track><s.Range /></s.Track>
          {{#each s.thumbs as |thumb|}}
            <s.Thumb @index={{thumb.index}} />
          {{/each}}
          <output data-test-yielded>{{s.min}}–{{s.max}} by {{s.step}}: {{s.values.length}}</output>
        </Slider>
      </template>,
    )
    const slider = new SliderHarness('price')
    await slider.tagNameOf('element').should.equal('span')
    await slider.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await slider.attributeOf('element', 'data-disabled').should.be.null()
    await the(slider.thumbs.length).should.equal(2)
    for (const thumb of slider.thumbs) {
      await slider.attributeOf(thumb, 'role').should.equal('slider')
      await slider.attributeOf(thumb, 'aria-valuemin').should.equal('0')
      await slider.attributeOf(thumb, 'aria-valuemax').should.equal('100')
      await slider.attributeOf(thumb, 'aria-orientation').should.equal('horizontal')
      await slider.attributeOf(thumb, 'tabindex').should.equal('0')
    }
    await slider.read('value').should.eql([25, 75])
    // Radix's names for a range
    await slider.read('labels').should.eql(['Minimum', 'Maximum'])
    await slider.read('min').should.equal(0)
    await slider.read('max').should.equal(100)
    // it yields its bounds, step and values
    await fixture('yielded').textOf().should.equal('0–100 by 1: 2')
    await slider.attributeOf(slider.part('track'), 'data-orientation').should.equal('horizontal')
    await slider.attributeOf(slider.part('range'), 'data-orientation').should.equal('horizontal')
    await a11yAudit()
  })

  test('the default thumb names, and @getThumbLabel', async function () {
    const label = (index: number, count: number) => `Band ${index + 1} of ${count}`
    await render(
      <template>
        <Slider @defaultValue={{array 50}} @name="one" as |s|>
          {{#each s.thumbs as |thumb|}}<s.Thumb @index={{thumb.index}} />{{/each}}
        </Slider>
        <Slider @defaultValue={{array 10 20 30}} @name="three" as |s|>
          {{#each s.thumbs as |thumb|}}<s.Thumb @index={{thumb.index}} />{{/each}}
        </Slider>
        <Slider @defaultValue={{array 10 20}} @getThumbLabel={{label}} @name="own" as |s|>
          {{#each s.thumbs as |thumb|}}<s.Thumb @index={{thumb.index}} />{{/each}}
        </Slider>
        <Slider @defaultValue={{array 10}} @name="labelled" as |s|>
          <span id="volume-label">Volume</span>
          <s.Thumb aria-labelledby="volume-label" />
        </Slider>
      </template>,
    )
    // ember-primitives' name for one
    await new SliderHarness('one').read('labels').should.eql(['Value'])
    await new SliderHarness('three')
      .read('labels')
      .should.eql(['Value 1 of 3', 'Value 2 of 3', 'Value 3 of 3'])
    await new SliderHarness('own').read('labels').should.eql(['Band 1 of 2', 'Band 2 of 2'])
    // aria-labelledby wins
    await new SliderHarness('labelled').read('labels').should.eql(['Volume'])
    await the(defaultSliderThumbLabel(1, 2)).should.equal('Maximum')
    await a11yAudit()
  })

  test('uncontrolled: the APG keys step the focused thumb, and commit each step', async function () {
    const values = new Values()
    await render(
      <template>
        <Slider
          @defaultValue={{array 50}}
          @onValueChange={{values.change}}
          @onValueCommit={{values.commit}}
          as |s|
        >
          <s.Thumb />
        </Slider>
      </template>,
    )
    const slider = new SliderHarness()
    await slider.focus()
    await slider.press('ArrowRight')
    // ArrowRight steps up
    await slider.read('value').should.eql([51])
    await slider.press('ArrowUp')
    // ArrowUp steps up
    await slider.read('value').should.eql([52])
    await slider.press('ArrowLeft')
    await slider.press('ArrowDown')
    // ArrowLeft and ArrowDown step down
    await slider.read('value').should.eql([50])
    await slider.press('PageUp')
    // PageUp steps ten
    await slider.read('value').should.eql([60])
    await slider.press('ArrowRight', { shiftKey: true })
    // Shift+Arrow steps ten
    await slider.read('value').should.eql([70])
    await slider.press('PageDown')
    await slider.read('value').should.eql([60])
    await slider.press('End')
    // End goes to the max
    await slider.read('value').should.eql([100])
    await slider.press('ArrowRight')
    // not past it
    await slider.read('value').should.eql([100])
    await slider.press('Home')
    // Home goes to the min
    await slider.read('value').should.eql([0])
    await the(values.changes).should.eql([[51], [52], [51], [50], [60], [70], [60], [100], [0]])
    // a key commits as it moves
    await the(values.commits).should.eql(values.changes)
    // focus stays on the thumb
    await slider.read('focused').should.equal(0)
    await a11yAudit()
  })

  test('controlled: @value is the value, and @onValueChange asks for a new one', async function () {
    const values = new Values()
    const asked: unknown[] = []
    const ask = (value: unknown) => asked.push(value)
    await render(
      <template>
        <Slider @value={{values.value}} @onValueChange={{values.change}} @name="taken" as |s|>
          {{#each s.thumbs as |thumb|}}<s.Thumb @index={{thumb.index}} />{{/each}}
        </Slider>
        <Slider @value={{array 10 90}} @onValueChange={{ask}} @name="kept" as |s|>
          {{#each s.thumbs as |thumb|}}<s.Thumb @index={{thumb.index}} />{{/each}}
        </Slider>
      </template>,
    )
    const taken = new SliderHarness('taken')
    await taken.press('ArrowRight', { thumb: 1 })
    await the(values.changes).should.eql([[25, 76]])
    // the caller took it
    await taken.read('value').should.eql([25, 76])

    values.value = [10, 90]
    await settled()
    // it follows @value
    await taken.read('value').should.eql([10, 90])

    const kept = new SliderHarness('kept')
    await kept.press('ArrowRight', { thumb: 0 })
    // it asked
    await the(asked).should.eql([[11, 90]])
    // but stays as the caller has it
    await kept.read('value').should.eql([10, 90])
    await a11yAudit()
  })

  test('a number value gives a number back, as ember-primitives does', async function () {
    const changes: unknown[] = []
    const change = (value: number) => changes.push(value)
    await render(
      <template>
        <Slider @defaultValue={{40}} @step={{5}} @onValueChange={{change}} as |s|>
          <s.Thumb />
        </Slider>
      </template>,
    )
    const slider = new SliderHarness()
    await slider.press('ArrowRight')
    await the(changes).should.eql([45])
    await slider.read('value').should.eql([45])
    await a11yAudit()
  })

  test('thumbs pass each other, and focus follows the value that moved', async function () {
    await render(
      <template>
        <Slider @defaultValue={{array 10 12}} @name="free" as |s|>
          {{#each s.thumbs as |thumb|}}<s.Thumb @index={{thumb.index}} />{{/each}}
        </Slider>
        <Slider @defaultValue={{array 10 12}} @minStepsBetweenThumbs={{1}} @name="apart" as |s|>
          {{#each s.thumbs as |thumb|}}<s.Thumb @index={{thumb.index}} />{{/each}}
        </Slider>
      </template>,
    )
    const free = new SliderHarness('free')
    await free.press('ArrowRight', { thumb: 0 })
    await free.press('ArrowRight')
    // they can meet
    await free.read('value').should.eql([12, 12])
    await free.press('ArrowRight')
    // and pass: the values stay sorted
    await free.read('value').should.eql([12, 13])
    // focus moved to the thumb now holding the value
    await free.read('focused').should.equal(1)

    const apart = new SliderHarness('apart')
    await apart.press('ArrowRight', { thumb: 0 })
    await apart.read('value').should.eql([11, 12])
    await apart.press('ArrowRight')
    // @minStepsBetweenThumbs keeps them a step apart
    await apart.read('value').should.eql([11, 12])
    await a11yAudit()
  })

  test('a @step array snaps to its values, evenly spaced', async function () {
    const changes: unknown[] = []
    const change = (value: number) => changes.push(value)
    await render(
      <template>
        <style>
          {{STYLE}}
        </style>
        <Slider
          @defaultValue={{10}}
          @step={{array 50 0 10 20 20}}
          @onValueChange={{change}}
          data-case
          as |s|
        >
          <s.Track><s.Range /></s.Track>
          <s.Thumb />
          <output data-test-yielded>{{#each s.tickValues as |tick|}}{{tick}} {{/each}}</output>
        </Slider>
      </template>,
    )
    const slider = new SliderHarness()
    // the ticks, sorted and unique
    await fixture('yielded').textOf().should.equal('0 10 20 50')
    await slider.read('min').should.equal(0)
    await slider.read('max').should.equal(50)
    await slider.read('value').should.eql([10])
    // one tick of three along
    await the(near(along(slider.part('range'), slider.element).size, 1 / 3)).should.be.true()

    await slider.press('ArrowRight')
    await slider.read('value').should.eql([20])
    await slider.press('ArrowRight')
    // the next tick, however far
    await slider.read('value').should.eql([50])
    await slider.press('Home')
    await the(changes).should.eql([20, 50, 0])
    await a11yAudit()
  })

  test('the range and thumbs place themselves, kept inside the track', async function () {
    const values = new Values()
    values.value = [0, 50]
    await render(
      <template>
        <style>
          {{STYLE}}
        </style>
        <Slider @value={{values.value}} @onValueChange={{values.change}} data-case as |s|>
          <s.Track><s.Range /></s.Track>
          {{#each s.thumbs as |thumb|}}<s.Thumb @index={{thumb.index}} />{{/each}}
        </Slider>
      </template>,
    )
    const slider = new SliderHarness()
    const range = along(slider.part('range'), slider.element)
    // the range starts at the first thumb
    await the(near(range.start, 0)).should.be.true()
    // and ends at the second
    await the(near(range.size, 0.5)).should.be.true()

    const thumb = along(slider.thumb(0), slider.element).size
    const [first, second] = slider.thumbs.map(element => along(element, slider.element))
    // at the min, the thumb touches the start
    await the(near(first!.start, 0)).should.be.true()
    // halfway, it is centred
    await the(near(second!.start + thumb / 2, 0.5)).should.be.true()

    values.value = [0, 100]
    await settled()
    const end = along(slider.thumb(1), slider.element)
    // at the max, it touches the end
    await the(near(end.start + end.size, 1)).should.be.true()
    await the(near(along(slider.part('range'), slider.element).size, 1)).should.be.true()
    await a11yAudit()
  })

  test('the pointer: a press on the track moves the nearest thumb, and a drag slides it', async function () {
    const values = new Values()
    await render(
      <template>
        <style>
          {{STYLE}}
        </style>
        <Slider
          @value={{values.value}}
          @onValueChange={{values.change}}
          @onValueCommit={{values.commit}}
          data-case
          as |s|
        >
          <s.Track><s.Range /></s.Track>
          {{#each s.thumbs as |thumb|}}<s.Thumb @index={{thumb.index}} />{{/each}}
        </Slider>
      </template>,
    )
    const slider = new SliderHarness()
    await slider.slideTo(60)
    // the nearer thumb moved there
    await slider.read('value').should.eql([25, 60])
    // and took focus
    await slider.read('focused').should.equal(1)
    // letting go commits
    await the(values.commits).should.eql([[25, 60]])

    await slider.drag(10, { thumb: 0 })
    // dragged
    await slider.read('value').should.eql([10, 60])
    await slider.read('focused').should.equal(0)
    await the(values.commits.at(-1)).should.eql([10, 60])

    await slider.drag(90, { thumb: 0 })
    // dragged past the other, the values stay sorted
    await slider.read('value').should.eql([60, 90])
    // and the dragged value keeps the focus
    await slider.read('focused').should.equal(1)
    await a11yAudit()
  })

  test('disabled: out of the tab order, and neither keys nor pointer move it', async function () {
    const values = new Values()
    await render(
      <template>
        <style>
          {{STYLE}}
        </style>
        <Slider
          @defaultValue={{array 50}}
          @disabled={{true}}
          @onValueChange={{values.change}}
          data-case
          as |s|
        >
          <s.Track><s.Range /></s.Track>
          <s.Thumb />
        </Slider>
      </template>,
    )
    const slider = new SliderHarness()
    await slider.read('isDisabled').should.be.true()
    await slider.attributeOf('element', 'aria-disabled').should.equal('true')
    await slider.attributeOf(slider.thumb(), 'tabindex').should.be.null()
    await slider.attributeOf(slider.thumb(), 'data-disabled').should.not.be.null()
    await slider.attributeOf(slider.part('track'), 'data-disabled').should.not.be.null()
    await tab()
    // Tab passes it by
    await slider.read('focused').should.equal(null)

    await triggerKeyEvent(slider.thumb(), 'keydown', 'ArrowRight')
    await slider.slideTo(90)
    await slider.read('value').should.eql([50])
    await the(values.changes).should.eql([])
    await a11yAudit()
  })

  test('vertical: up is up, and the values run from the bottom', async function () {
    const values = new Values()
    values.value = [50]
    await render(
      <template>
        <style>
          {{STYLE}}
        </style>
        <Slider
          @value={{values.value}}
          @onValueChange={{values.change}}
          @orientation="vertical"
          data-case
          as |s|
        >
          <s.Track><s.Range /></s.Track>
          <s.Thumb />
        </Slider>
      </template>,
    )
    const slider = new SliderHarness()
    await slider.read('orientation').should.equal('vertical')
    await slider.attributeOf(slider.thumb(), 'aria-orientation').should.equal('vertical')
    await slider.press('ArrowUp')
    await slider.read('value').should.eql([51])
    await slider.press('ArrowLeft')
    await slider.read('value').should.eql([50])

    const range = along(slider.part('range'), slider.element)
    // the range fills from the bottom
    await the(near(range.start, 0)).should.be.true()
    // to the thumb
    await the(near(range.size, 0.5)).should.be.true()

    await slider.slideTo(20)
    // a press near the bottom is near the min
    await slider.read('value').should.eql([20])
    await a11yAudit()
  })

  test('RTL: the values run from the right, and the arrows follow', async function () {
    const values = new Values()
    values.value = [25]
    await render(
      <template>
        <style>
          {{STYLE}}
        </style>
        <DirectionProvider @dir="rtl">
          <Slider @value={{values.value}} @onValueChange={{values.change}} data-case as |s|>
            <s.Track><s.Range /></s.Track>
            <s.Thumb />
          </Slider>
        </DirectionProvider>
      </template>,
    )
    const slider = new SliderHarness()
    const root = slider.element.getBoundingClientRect()
    const box = slider.part('range').getBoundingClientRect()
    // the range fills from the right
    await the(near((root.right - box.right) / root.width, 0)).should.be.true()
    const range = along(slider.part('range'), slider.element)
    // a quarter of the way
    await the(near(range.size, 0.25)).should.be.true()
    const thumb = along(slider.thumb(), slider.element)
    // the thumb is a quarter in, from the right
    await the(near(thumb.start, 0.25 * (1 - thumb.size))).should.be.true()

    await slider.press('ArrowLeft')
    // ArrowLeft steps up, right to left
    await slider.read('value').should.eql([26])
    await slider.press('ArrowRight')
    // ArrowRight steps down
    await slider.read('value').should.eql([25])

    await slider.slideTo(75)
    // a press three quarters from the right
    await slider.read('value').should.eql([75])
    await a11yAudit()
  })

  test('@inverted runs the values the other way', async function () {
    await render(
      <template>
        <style>
          {{STYLE}}
        </style>
        <Slider @defaultValue={{array 25}} @inverted={{true}} data-case as |s|>
          <s.Track><s.Range /></s.Track>
          <s.Thumb />
        </Slider>
      </template>,
    )
    const slider = new SliderHarness()
    const root = slider.element.getBoundingClientRect()
    const box = slider.part('range').getBoundingClientRect()
    // it fills from the right
    await the(near((root.right - box.right) / root.width, 0)).should.be.true()
    await slider.press('ArrowLeft')
    // from the right, ArrowLeft steps up
    await slider.read('value').should.eql([26])
    await a11yAudit()
  })

  test('@fieldName puts each value in its form, and tells the form when it changes', async function () {
    let inputs = 0
    const count = () => inputs++
    await render(
      <template>
        <form id="filters" data-test-filters {{on "input" count}}>
          <Slider @defaultValue={{array 20 80}} @fieldName="price" @name="price" as |s|>
            {{#each s.thumbs as |thumb|}}<s.Thumb @index={{thumb.index}} />{{/each}}
          </Slider>
        </form>
        <Slider @defaultValue={{array 3}} @fieldName="rating" @form="filters" @name="rating" as |s|>
          <s.Thumb />
        </Slider>
      </template>,
    )
    // Not `form`: a binding by that name would turn the template's <form> into a call to it.
    const filters = fixture('filters').element as HTMLFormElement
    await the([...new FormData(filters).entries()]).should.eql([
      ['price[]', '20'],
      ['price[]', '80'],
      ['rating', '3'],
    ])
    await new SliderHarness('price').press('ArrowRight', { thumb: 0 })
    await the(new FormData(filters).getAll('price[]')).should.eql(['21', '80'])
    // an input event bubbled to the form
    await the(inputs).should.equal(1)
    await a11yAudit()
  })
})

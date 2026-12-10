import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Heart } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Icon, Rating } from '@ember-joinery/ember'
import { IconHarness, RatingHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { RatingWithIcons } from 'test-app/tests/helpers/harnesses/components/rating'

/** A colour as the browser resolves it, for comparing with a token. */
function resolved(color: string): string {
  const probe = document.createElement('span')
  probe.style.color = color
  getRootElement().append(probe)
  const value = getComputedStyle(probe).color
  probe.remove()
  return value
}

/**
 * The space between one element's bottom and the next one's top, in CSS pixels: the test
 * container is drawn scaled, so its boxes are measured in layout pixels.
 */
function spaceBetween(above: HTMLElement, below: HTMLElement): number {
  const container = getRootElement() as HTMLElement
  const scale = container.getBoundingClientRect().width / container.offsetWidth
  return (below.getBoundingClientRect().top - above.getBoundingClientRect().bottom) / scale
}

module('Integration | components | rating', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders the primitive with its classes, a legend, and a lucide star per item', async function () {
    await render(
      <template>
        <Rating @name="recipe" @defaultValue={{3}}>
          <:label>Rate this recipe</:label>
        </Rating>
      </template>,
    )
    const rating = new RatingHarness('recipe')
    await rating.tagNameOf('element').should.equal('fieldset')
    await rating.classesOf('element').should.include('jn-rating')
    await rating.attributeOf('element', 'data-slot').should.equal('rating')
    await rating.attributeOf('element', 'data-size').should.equal('default')
    await rating.attributeOf('element', 'role').should.equal('radiogroup')
    const label = rating.part('label')
    await rating.tagNameOf(label).should.equal('legend')
    await rating.classesOf(label).should.include('jn-rating-label')
    await rating.attributeOf(label, 'data-slot').should.equal('rating-label')
    await rating.textOf(label).should.equal('Rate this recipe')
    await rating.read('label').should.equal('Rate this recipe')
    const items = rating.part('items')
    await rating.classesOf(items).should.include('jn-rating-items')
    await rating.attributeOf(items, 'data-slot').should.equal('rating-items')
    await rating.classesOf(rating.item(1)).should.include('jn-rating-item')
    await rating.attributeOf(rating.item(1), 'data-slot').should.equal('rating-item')
    const star = rating.find(IconHarness)
    // the star is hidden from assistive technology
    await star.read('isDecorative').should.be.true()
    await star.classesOf('element').should.include('lucide')
    await star.classesOf('element').should.include('jn-rating-icon')
    await rating.read('stars').should.equal('★ ★ ★ ☆ ☆')
    await rating.read('labelOf', 3).should.equal('3 stars')
    // mb-2 under the legend
    await the(Math.round(spaceBetween(rating.part('label'), rating.part('items')))).should.equal(8)
    await a11yAudit()
  })

  test('its stylesheet draws outlined stars, filled in --primary up to the rating', async function () {
    await render(
      <template>
        <Rating @name="default" @defaultValue={{2}} aria-label="Default" />
        <Rating @name="sm" @size="sm" aria-label="Small" />
        <Rating @name="lg" @size="lg" aria-label="Large" />
      </template>,
    )
    const rating = new RatingWithIcons('default')
    const on = rating.iconOf(2)
    const off = rating.iconOf(3)
    // default: 20px stars
    await rating.styleOf(on, 'width').should.equal('20px')
    await rating.styleOf(on, 'color').should.equal(resolved('var(--primary)'))
    await rating.styleOf(on, 'fill').should.equal(resolved('var(--primary)'))
    await rating.styleOf(off, 'color').should.equal(resolved('var(--muted-foreground)'))
    // outlined
    await rating.styleOf(off, 'fill').should.equal('rgba(0, 0, 0, 0)')
    // gap-1
    await rating.styleOf(rating.part('items'), 'column-gap').should.equal('4px')
    const radio = rating.input(1)
    // the radio is visually hidden
    await rating.styleOf(radio, 'position').should.equal('absolute')
    await rating.styleOf(radio, 'width').should.equal('1px')
    // no fieldset frame
    await rating.styleOf('element', 'border-top-width').should.equal('0px')
    const sm = new RatingWithIcons('sm')
    // sm: 16px
    await sm.styleOf(sm.iconOf(1), 'width').should.equal('16px')
    const lg = new RatingWithIcons('lg')
    // lg: 24px
    await lg.styleOf(lg.iconOf(1), 'width').should.equal('24px')
    await a11yAudit()
  })

  test('half ratings: each item is half a star, flipped right to left', async function () {
    await render(
      <template>
        <Rating @name="ltr" @step={{0.5}} @defaultValue={{1.5}} aria-label="Rating" />
        <DirectionProvider @dir="rtl">
          <Rating @name="rtl" @step={{0.5}} @defaultValue={{1.5}} aria-label="تقييم" />
        </DirectionProvider>
      </template>,
    )
    const ltr = new RatingWithIcons('ltr')
    await ltr.read('total').should.equal(10)
    await ltr.attributeOf(ltr.item(0.5), 'data-half').should.equal('start')
    await ltr.attributeOf(ltr.item(1), 'data-half').should.equal('end')
    // half of a 20px star
    await the(ltr.labelElement(0.5).offsetWidth).should.equal(10)
    const start = await ltr.boxOf(ltr.iconOf(0.5))
    const startBox = await ltr.boxOf(ltr.labelElement(0.5))
    // the start half shows its left
    await the(Math.round(start.left)).should.equal(Math.round(startBox.left))
    const end = await ltr.boxOf(ltr.iconOf(1))
    const endBox = await ltr.boxOf(ltr.labelElement(1))
    // the end half shows its right
    await the(Math.round(end.right)).should.equal(Math.round(endBox.right))
    // a gap after each star
    await ltr.styleOf(ltr.item(1), 'margin-inline-end').should.equal('4px')
    await ltr.read('stars').should.equal('★ ★ ★ ☆ ☆ ☆ ☆ ☆ ☆ ☆')

    const rtl = new RatingWithIcons('rtl')
    const first = await rtl.boxOf(rtl.item(0.5))
    const second = await rtl.boxOf(rtl.item(1))
    // the first half on the right
    await the(first.left > second.left).should.be.true()
    const rtlStart = await rtl.boxOf(rtl.iconOf(0.5))
    const rtlStartBox = await rtl.boxOf(rtl.labelElement(0.5))
    // right to left, the start half shows its right
    await the(Math.round(rtlStart.right)).should.equal(Math.round(rtlStartBox.right))
    await a11yAudit()
  })

  test('the keyboard: a ring on the stars while a radio has focus; the arrows pick', async function () {
    await render(<template><Rating @defaultValue={{2}} aria-label="Rating" /></template>)
    const rating = new RatingHarness()
    await rating.styleOf(rating.part('items'), 'box-shadow').should.equal('none')
    await tab()
    await rating.read('focused').should.equal(2)
    // has-[:focus-visible]:ring-3
    await rating.styleOf(rating.part('items'), 'box-shadow').should.not.equal('none')
    await rating.press('ArrowRight')
    await rating.read('value').should.equal(3)
    await a11yAudit()
  })

  test('controlled, readonly, display-only and disabled', async function () {
    class State {
      @tracked value = 1
    }
    const state = new State()
    const set = (value: number) => (state.value = value)
    await render(
      <template>
        <Rating @name="controlled" @value={{state.value}} @onValueChange={{set}} aria-label="A" />
        <Rating @name="readonly" @value={{3}} @readonly={{true}} aria-label="B" />
        <Rating @name="display" @value={{4}} @interactive={{false}} />
        <Rating @name="shown" @value={{4}} @interactive={{false}}>
          <:label as |s|>{{s.value}} of {{s.total}}</:label>
        </Rating>
        <Rating @name="disabled" @value={{2}} @disabled={{true}} aria-label="C" />
      </template>,
    )
    const controlled = new RatingHarness('controlled')
    await controlled.select(4)
    await the(state.value).should.equal(4)
    await controlled.read('value').should.equal(4)
    state.value = 2
    await rerender()
    await controlled.read('stars').should.equal('★ ★ ☆ ☆ ☆')

    const readonly = new RatingWithIcons('readonly')
    await readonly.read('isReadonly').should.be.true()
    await readonly.select(5)
    await readonly.read('value').should.equal(3)
    await readonly.styleOf(readonly.labelElement(1), 'cursor').should.equal('default')

    const display = new RatingHarness('display')
    await display.read('summary').should.equal('Rated 4 out of 5')
    const shown = new RatingHarness('shown')
    await shown.tagNameOf(shown.part('label')).should.equal('span')
    await shown.textOf(shown.part('label')).should.equal('4 of 5')
    await shown.read('summary').should.equal('')
    // the gap alone spaces a span label, as a legend’s margin does
    await the(Math.round(spaceBetween(shown.part('label'), shown.part('items')))).should.equal(8)

    const disabled = new RatingHarness('disabled')
    await disabled.read('isDisabled').should.be.true()
    await disabled.styleOf('element', 'opacity').should.equal('0.5')
    await a11yAudit()
  })

  test('@icon draws another lucide icon, and @itemLabel names the items', async function () {
    const hearts = (value: number) => `${value} heart${value === 1 ? '' : 's'}`
    await render(
      <template>
        <Rating @icon={{Heart}} @itemLabel={{hearts}} @max={{3}} aria-label="Love it" />
        <Icon @icon={{Heart}} data-test-heart />
      </template>,
    )
    const rating = new RatingWithIcons()
    // lucide's Heart
    await the(rating.iconOf(1).innerHTML).should.equal(
      new FixtureHarness('heart').element.innerHTML,
    )
    await the(rating.options.map(value => rating.labelOf(value))).should.eql([
      '1 heart',
      '2 hearts',
      '3 hearts',
    ])
    await a11yAudit()
  })
})

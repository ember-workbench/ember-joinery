import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { fillIn, render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Rating,
  ratingPercent,
  ratingValues,
  type RatingIconSignature,
} from '@ember-joinery/primitives/rating'
import { RatingHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { RatingParts } from 'test-app/tests/helpers/harnesses/primitives/rating'

module('Integration | primitives | rating', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a radio group of five native radios, each named, with nothing picked', async function () {
    await render(<template><Rating @name="recipe" aria-label="Rate this recipe" /></template>)
    const rating = new RatingParts('recipe')
    await rating.tagNameOf('element').should.equal('fieldset')
    await rating.attributeOf('element', 'role').should.equal('radiogroup')
    await rating.attributeOf('element', 'data-total').should.equal('5')
    await rating.attributeOf('element', 'data-value').should.equal('0')
    await rating.attributeOf('element', 'aria-readonly').should.be.null()
    await rating.attributeOf('element', 'data-readonly').should.be.null()
    await rating.read('options').should.eql([1, 2, 3, 4, 5])
    await rating.read('value').should.equal(0)
    await rating.read('stars').should.equal('☆ ☆ ☆ ☆ ☆')
    await rating.read('label').should.equal('Rate this recipe')
    await the(rating.options.map(value => rating.labelOf(value))).should.eql([
      '1 star',
      '2 stars',
      '3 stars',
      '4 stars',
      '5 stars',
    ])
    const names = new Set(rating.options.map(value => rating.input(value).name))
    // its radios share a name of their own
    await the(names.size).should.equal(1)
    // the default icon
    await rating.textOf(rating.iconOf(1)).should.equal('★')
    await a11yAudit()
  })

  test('a click picks a rating, and a click on the same one clears it', async function () {
    const changes: number[] = []
    const record = (value: number) => changes.push(value)
    await render(<template><Rating @onValueChange={{record}} aria-label="Rating" /></template>)
    const rating = new RatingParts()
    await rating.select(3)
    await rating.read('value').should.equal(3)
    await rating.read('stars').should.equal('★ ★ ★ ☆ ☆')
    await the(rating.input(3).checked).should.be.true()
    await rating.select(5)
    await rating.read('stars').should.equal('★ ★ ★ ★ ★')
    await rating.select(5)
    // the same one again clears it
    await rating.read('value').should.equal(0)
    await rating.locate('checked').should.be.absent()
    await the(changes).should.eql([3, 5, 0])
    await a11yAudit()
  })

  test('controlled: @value shows, and a pick only asks', async function () {
    class State {
      @tracked value = 2
    }
    const state = new State()
    const asked: number[] = []
    const ask = (value: number) => asked.push(value)
    await render(
      <template>
        <Rating @value={{state.value}} @onValueChange={{ask}} aria-label="Rating" />
      </template>,
    )
    const rating = new RatingHarness()
    await rating.read('value').should.equal(2)
    await rating.select(4)
    await the(asked).should.eql([4])
    // it stays at the controlled value
    await rating.read('value').should.equal(2)
    // its radio is put back
    await the(rating.input(2).checked).should.be.true()
    await the(rating.input(4).checked).should.be.false()
    state.value = 4
    await rerender()
    await rating.read('stars').should.equal('★ ★ ★ ★ ☆')
    await a11yAudit()
  })

  test('@defaultValue, @max and two ratings on a page apart', async function () {
    await render(
      <template>
        <Rating @name="first" @defaultValue={{1}} aria-label="First" />
        <Rating @name="second" @max={{7}} aria-label="Second" />
      </template>,
    )
    const first = new RatingHarness('first')
    const second = new RatingHarness('second')
    await first.read('value').should.equal(1)
    await second.read('total').should.equal(7)
    await second.select(7)
    await second.read('value').should.equal(7)
    // one rating leaves the other alone
    await first.read('value').should.equal(1)
    await the(first.input(1).name).should.not.equal(second.input(1).name)
    await a11yAudit()
  })

  test('half ratings: @step={{0.5}} gives an item to each half', async function () {
    await render(
      <template><Rating @step={{0.5}} @defaultValue={{3.5}} aria-label="Rating" /></template>,
    )
    const rating = new RatingHarness()
    await rating.read('total').should.equal(10)
    await rating.read('options').should.eql([0.5, 1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5])
    await rating.read('value').should.equal(3.5)
    await rating.attributeOf('element', 'data-value').should.equal('3.5')
    await rating.read('stars').should.equal('★ ★ ★ ★ ★ ★ ★ ☆ ☆ ☆')
    await rating.read('labelOf', 3.5).should.equal('3.5 stars')
    await rating.select(1.5)
    await rating.read('value').should.equal(1.5)
    await rating.select(1.5)
    await rating.read('value').should.equal(0)
    await a11yAudit()
  })

  test('data-percent-selected says how much of each item a rating fills', async function () {
    await render(<template><Rating @value={{3.5}} @interactive={{false}} /></template>)
    const rating = new RatingHarness()
    await the(rating.options.map(value => rating.percentOf(value))).should.eql([
      100, 100, 100, 50, 0,
    ])
    await the(ratingPercent(4, 3.25, 1)).should.equal(25)
    // steps add up without drift
    await the(ratingValues(1, 0.1)).should.have.length(10)
    await the(ratingValues(3, 0)).should.eql([])
    await a11yAudit()
  })

  test('a range input picks values between the items', async function () {
    const Icon: TOC<RatingIconSignature> = <template>{{@value}}</template>
    await render(
      <template>
        <Rating as |r|>
          <legend>Rating</legend>
          <r.Range step="0.25" aria-label="Fine rating" />
          <r.Stars @icon={{Icon}} />
        </Rating>
      </template>,
    )
    const rating = new RatingParts()
    await rating.select(2.75)
    await rating.read('value').should.equal(2.75)
    await rating.read('stars').should.equal('★ ★ ☆ ☆ ☆')
    await rating.read('percentOf', 3).should.equal(75)
    await rating.select(4)
    // an item still picks
    await rating.read('value').should.equal(4)
    // the icon component
    await rating.textOf(rating.iconOf(2)).should.equal('2')
    await a11yAudit()
  })

  test('the range input goes back to the shown value when the value does not change', async function () {
    await render(
      <template>
        <Rating @name="controlled" @value={{2}} as |r|>
          <legend>Controlled</legend>
          <r.Range aria-label="Controlled rating" />
        </Rating>
        <Rating @name="readonly" @defaultValue={{2}} @readonly={{true}} as |r|>
          <legend>Readonly</legend>
          <r.Range aria-label="Readonly rating" />
        </Rating>
      </template>,
    )
    for (const name of ['controlled', 'readonly']) {
      const range = document.querySelector<HTMLInputElement>(
        `[data-test-jn-name="${name}"] [data-test-jn-part="range"]`,
      )!
      await fillIn(range, '4')
      await the(range.value).should.equal('2')
      await new RatingHarness(name).read('value').should.equal(2)
    }
    await a11yAudit()
  })

  test('the default summary counts up to @max, whatever the step', async function () {
    await render(
      <template>
        <Rating @name="halves" @value={{2.5}} @step={{0.5}} @interactive={{false}} />
      </template>,
    )
    await new RatingHarness('halves').read('summary').should.equal('Rated 2.5 out of 5')
    await a11yAudit()
  })

  test('@icon: a string, or a component told each item’s state', async function () {
    const Face: TOC<RatingIconSignature> = <template>
      <span data-face ...attributes>{{if @isSelected "(x)" "()"}}</span>
    </template>
    await render(
      <template>
        <Rating @name="text" @icon="x" aria-label="Text" />
        <Rating @name="faces" @icon={{Face}} @defaultValue={{2}} aria-label="Faces" />
      </template>,
    )
    const text = new RatingHarness('text')
    // each icon’s text
    await text.read('starTexts').should.equal('x x x x x')
    const faces = new RatingParts('faces')
    await faces.read('starTexts').should.equal('(x) (x) () () ()')
    await faces.select(3)
    await faces.read('starTexts').should.equal('(x) (x) (x) () ()')
    // the component renders in the item
    await faces.locate(faces.faceOf(3)).should.not.be.absent()
    await a11yAudit()
  })

  test('the harness fills in a number input of the block’s own for values between items', async function () {
    class State {
      @tracked value = 2
      set = (value: number) => (this.value = value)
    }
    const state = new State()
    const setFrom = (event: Event) =>
      state.set(parseFloat((event.target as HTMLInputElement).value))
    await render(
      <template>
        <Rating @value={{state.value}} @onValueChange={{state.set}} aria-label="Score" as |r|>
          <input
            type="number"
            min="0"
            max="5"
            step="0.1"
            aria-label="Score, to a tenth"
            value={{r.value}}
            {{on "change" setFrom}}
          />
          <r.Stars />
        </Rating>
      </template>,
    )
    const rating = new RatingHarness()
    await rating.select(3.4)
    await rating.read('value').should.equal(3.4)
    await rating.read('percentOf', 4).should.equal(40)
    await rating.select(5)
    // an item still picks
    await rating.read('value').should.equal(5)
    await a11yAudit()
  })

  test('@readonly shows its rating but keeps it, its radios included', async function () {
    await render(
      <template><Rating @value={{2}} @readonly={{true}} aria-label="Rating" /></template>,
    )
    const rating = new RatingParts()
    await rating.read('isReadonly').should.be.true()
    await rating.attributeOf('element', 'aria-readonly').should.equal('true')
    await rating.attributeOf('element', 'data-readonly').should.not.be.null()
    await rating.attributeOf(rating.item(1), 'data-readonly').should.not.be.null()
    await rating.clickInput(4)
    await rating.read('value').should.equal(2)
    // the click is cancelled
    await the(rating.checked?.value).should.equal('2')
    await rating.focus()
    await rating.press('ArrowRight')
    // the arrow keys change nothing
    await the(rating.checked?.value).should.equal('2')
    await a11yAudit()
  })

  test('@interactive={{false}} summarises itself, or shows its label block', async function () {
    await render(
      <template>
        <Rating @name="plain" @value={{2}} @interactive={{false}} />
        <Rating @name="labelled" @value={{4}} @interactive={{false}}>
          <:label as |state|>{{state.value}} of {{state.total}}</:label>
        </Rating>
        <Rating
          @name="worded"
          @value={{3}}
          @interactive={{false}}
          @summary={{(summarise)}}
          @itemLabel={{(starWord)}}
        />
      </template>,
    )
    const plain = new RatingHarness('plain')
    await plain.read('isReadonly').should.be.true()
    await plain.read('summary').should.equal('Rated 2 out of 5')
    await plain.select(4)
    await plain.read('value').should.equal(2)
    const labelled = new RatingHarness('labelled')
    await labelled.read('summary').should.equal('')
    await labelled.textOf(labelled.part('label')).should.equal('4 of 5')
    const worded = new RatingHarness('worded')
    await worded.read('summary').should.equal('Note : 3 / 5')
    await worded.read('labelOf', 2).should.equal('2 étoiles')
    await a11yAudit()
  })

  test('the <:label> block is a legend that names the group', async function () {
    await render(
      <template>
        <Rating>
          <:label>Rate me</:label>
        </Rating>
      </template>,
    )
    const rating = new RatingParts()
    await rating.textOf('legend').should.equal('Rate me')
    await rating.read('label').should.equal('Rate me')
    await a11yAudit()
  })

  test('keyboard: Tab reaches the picked radio; the arrows move and pick; Space clears', async function () {
    await render(
      <template>
        <button type="button">Before</button>
        <Rating @defaultValue={{2}} aria-label="Rating" />
      </template>,
    )
    const rating = new RatingHarness()
    await tab()
    await tab()
    // Tab lands on the picked radio
    await rating.read('focused').should.equal(2)
    await rating.press('ArrowRight')
    await rating.read('focused').should.equal(3)
    // and picks it
    await rating.read('value').should.equal(3)
    await rating.press('ArrowLeft')
    await rating.read('value').should.equal(2)
    await rating.press('ArrowLeft')
    await rating.press('ArrowLeft')
    // going round at the start
    await rating.read('value').should.equal(5)
    await rating.press(' ')
    // Space on the picked one clears it
    await rating.read('value').should.equal(0)
    await a11yAudit()
  })

  test('RTL: the first item is on the right, and the arrows swap', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Rating @defaultValue={{1}} aria-label="تقييم" as |r|>
            <r.Stars style="display: flex" />
          </Rating>
        </DirectionProvider>
      </template>,
    )
    const rating = new RatingHarness()
    const [first, second] = rating.items
    const firstBox = await rating.boxOf(first!)
    const secondBox = await rating.boxOf(second!)
    // the first item on the right
    await the(firstBox.left > secondBox.left).should.be.true()
    await rating.focus()
    await rating.press('ArrowLeft')
    // ArrowLeft moves on, right to left
    await rating.read('value').should.equal(2)
    await a11yAudit()
  })

  test('in a form, @formName submits the rating; @disabled disables it', async function () {
    class State {
      @tracked disabled = false
    }
    const state = new State()
    await render(
      <template>
        <form data-test-form>
          <Rating
            @formName="stars"
            @defaultValue={{4}}
            @disabled={{state.disabled}}
            aria-label="Rating"
          />
        </form>
      </template>,
    )
    const formElement = new FixtureHarness('form').element as HTMLFormElement
    await the([...new FormData(formElement).entries()]).should.eql([['stars', '4']])
    const rating = new RatingHarness()
    state.disabled = true
    await rerender()
    await rating.read('isDisabled').should.be.true()
    await rating.attributeOf('element', 'data-disabled').should.not.be.null()
    // every radio is disabled
    await the(
      rating.options.every(value => rating.input(value).matches(':disabled')),
    ).should.be.true()
    await rating.read('value').should.equal(4)
    await a11yAudit()
  })

  test('the harness fails clearly for a value it has no item for', async function (assert) {
    await render(<template><Rating aria-label="Rating" /></template>)
    await assert.rejects(new RatingHarness().select(6), /has no item worth 6/)
    await a11yAudit()
  })
})

function summarise() {
  return ({ value, total }: { value: number; total: number }) => `Note : ${value} / ${total}`
}

function starWord() {
  return (value: number) => `${value} étoile${value === 1 ? '' : 's'}`
}

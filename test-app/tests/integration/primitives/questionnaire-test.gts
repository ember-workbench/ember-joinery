import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { HeadlessQuestionnaire } from 'test-app/tests/helpers/harnesses/primitives/questionnaire'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Questionnaire } from '@ember-joinery/primitives/questionnaire'
import { the } from '@ember-joinery/test-support'

const ITEMS = [
  { name: 'prototype', required: true, choices: [{ value: 'delegation' }, { value: 'questions' }] },
  { name: 'detail', required: false, choices: [{ value: 'focused' }, { value: 'complete' }] },
]

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** The same two items, without choices: for tests with no shortcuts, which render fewer. */
const STEPS = [{ name: 'prototype', required: true }, { name: 'detail' }]

module('Integration | primitives | questionnaire', function (hooks) {
  setupRenderingTest(hooks)

  test('headless: native parts, no styles, the same behaviour', async function () {
    let answers: FormData | undefined
    const submit = (event: SubmitEvent) => {
      event.preventDefault()
      answers = new FormData(event.currentTarget as HTMLFormElement)
    }
    await render(
      <template>
        <Questionnaire @name="q" @items={{ITEMS}} @shortcuts="letters" @onSubmit={{submit}} as |q|>
          <q.Progress />
          <q.Item @name="prototype" @required={{true}} as |i|>
            <i.Title>What should we prototype next?</i.Title>
            <i.Description>Choose a direction or write your own.</i.Description>
            <i.Choices>
              <i.Choice @value="delegation" as |c|>
                <c.Input />
                <c.Label>Delegation</c.Label>
                <c.Shortcut />
                <span data-test-checked>{{if c.isChecked "checked" "unchecked"}} {{c.type}}</span>
              </i.Choice>
              <i.Choice @value="questions" as |c|>
                <c.Input />
                <c.Label>Question prompts</c.Label>
                <c.Shortcut />
              </i.Choice>
              <i.Input aria-label="Another answer" placeholder="Type another answer…" />
            </i.Choices>
            <i.Error />
          </q.Item>
          <q.Item @name="detail" as |i|>
            <i.Title>How much detail?</i.Title>
            <i.Choices>
              <i.Choice @value="focused" as |c|><c.Input /><c.Label>Focused</c.Label></i.Choice>
              <i.Choice @value="complete" as |c|><c.Input /><c.Label>Complete</c.Label></i.Choice>
            </i.Choices>
            <i.Error />
          </q.Item>
          <q.Previous />
          <q.Skip />
          <q.Next />
          <q.Submit />
        </Questionnaire>
      </template>,
    )
    const q = new HeadlessQuestionnaire('q')
    // Before 7.1, Ember gives an element rendered through `As` `ember-view`; rendering() leaves
    // that out.
    await q.tagNameOf('form').should.equal('form')
    // the form has no classes
    await the(rendering(q.form).classes).should.eql([])
    // headless: no styled slots
    await q.attributeOf('form', 'data-slot').should.be.null()
    await q.tagNameOf(q.item()).should.equal('fieldset')
    // nor has an item
    await the(rendering(q.item()).classes).should.eql([])
    await q.textOf('legend').should.equal('What should we prototype next?')
    await q.read('progressText').should.equal('Question 1 of 2')
    await q.read('shortcut', 'delegation').should.equal('A')
    await q.read('choiceLabel', 'delegation').should.equal('Delegation')
    // a choice yields its state
    await fixture('checked').textOf().should.equal('unchecked radio')
    // English defaults
    await q.textOf(q.button('next')).should.equal('Next')
    await q.textOf(q.button('previous')).should.equal('Previous')

    await q.choose('questions')
    await q.read('isChecked', 'questions').should.be.true()
    await q.next()
    await q.read('activeItem').should.equal('detail')
    await q.textOf(q.button('skip')).should.equal('Skip')
    await q.skip()
    await the(answers && [...answers.entries()]).should.eql([['prototype', 'questions']])
    await a11yAudit()
  })

  test('headless keyboard: arrows move between answers and items, Enter confirms, shortcuts pick', async function () {
    let submitted = 0
    const submit = (event: SubmitEvent) => {
      event.preventDefault()
      submitted += 1
    }
    await render(
      <template>
        <Questionnaire @name="q" @items={{ITEMS}} @shortcuts="numbers" @onSubmit={{submit}} as |q|>
          <q.Item @name="prototype" @required={{true}} as |i|>
            <i.Title>Prototype</i.Title>
            <i.Choices>
              <i.Choice @value="delegation" as |c|>
                <c.Input />
                <c.Label>Delegation</c.Label>
                <c.Shortcut />
              </i.Choice>
              <i.Choice @value="questions" as |c|>
                <c.Input />
                <c.Label>Questions</c.Label>
                <c.Shortcut />
              </i.Choice>
            </i.Choices>
          </q.Item>
          <q.Item @name="detail" @multiple={{true}} as |i|>
            <i.Title>Detail</i.Title>
            <i.Choices>
              <i.Choice @value="focused" as |c|><c.Input /><c.Label>Focused</c.Label></i.Choice>
              <i.Choice @value="complete" as |c|><c.Input /><c.Label>Complete</c.Label></i.Choice>
            </i.Choices>
          </q.Item>
          <q.Previous />
          <q.Next />
          <q.Submit />
        </Questionnaire>
      </template>,
    )
    const q = new HeadlessQuestionnaire('q')
    // numbers
    await q.read('shortcut', 'delegation').should.equal('1')
    await q.attributeOf(q.choiceInput('delegation'), 'type').should.equal('radio')
    await q.attributeOf(q.choiceInput('delegation'), 'aria-keyshortcuts').should.equal('1')
    await q.locate(q.item()).focus()
    await q
      .attributeOf(q.item(), 'aria-keyshortcuts')
      .should.equal('Meta+Enter Control+Enter ArrowUp ArrowDown')
    await q.press('ArrowDown')
    // ArrowDown goes to the first answer
    await q.isFocusedAt(q.choiceInput('delegation')).should.be.true()
    // a radio picks itself
    await q.read('isChecked', 'delegation').should.be.true()
    await q.press('2')
    // a shortcut picks its answer
    await q.read('isChecked', 'questions').should.be.true()
    await q.isFocusedAt(q.choiceInput('questions')).should.be.true()
    await q.press('Enter')
    // Enter on a checked answer confirms the item
    await q.read('activeItem').should.equal('detail')
    // and the next item takes focus
    await q.read('isItemFocused').should.be.true()

    await q.press('ArrowLeft')
    // ArrowLeft goes back
    await q.read('activeItem').should.equal('prototype')
    await q.press('ArrowRight')
    // ArrowRight moves on from an answered item
    await q.read('activeItem').should.equal('detail')
    // @multiple: checkboxes
    await q.attributeOf(q.choiceInput('focused'), 'type').should.equal('checkbox')
    await q.locate(q.item()).focus()
    await q.press('Enter', { ctrlKey: true })
    // an optional item unanswered: not yet
    await the(submitted).should.equal(0)
    // it asks for an answer or a skip
    await q.read('isInvalid').should.be.true()
    await q.press('1')
    // a shortcut toggles a checkbox
    await q.read('checked').should.eql(['focused'])
    await q.locate(q.item()).focus()
    await q.press('Enter', { ctrlKey: true })
    // Control+Enter on the last item submits
    await the(submitted).should.equal(1)
    await a11yAudit()
  })

  test('headless, controlled: @item, @checked and @value, each with its change callback', async function () {
    class State {
      @tracked item = 'detail'
      @tracked focused = true
      @tracked note = 'Short'
      items: string[] = []
      checks: boolean[] = []
      setItem = (item: string) => {
        this.items.push(item)
        this.item = item
      }
      setFocused = (checked: boolean) => {
        this.checks.push(checked)
        this.focused = checked
      }
      setNote = (note: string) => (this.note = note.toUpperCase())
    }
    const state = new State()
    await render(
      <template>
        <Questionnaire
          @name="q"
          @items={{STEPS}}
          @item={{state.item}}
          @onItemChange={{state.setItem}}
          as |q|
        >
          <q.Item @name="prototype" @required={{true}} as |i|>
            <i.Title>Prototype</i.Title>
            <i.Choices>
              <i.Choice @value="delegation" as |c|><c.Input /><c.Label
                >Delegation</c.Label></i.Choice>
            </i.Choices>
          </q.Item>
          <q.Item @name="detail" @multiple={{true}} as |i|>
            <i.Title>Detail</i.Title>
            <i.Choices>
              <i.Choice
                @value="focused"
                @checked={{state.focused}}
                @onCheckedChange={{state.setFocused}}
                as |c|
              ><c.Input /><c.Label>Focused</c.Label></i.Choice>
              <i.Input aria-label="A note" @value={{state.note}} @onValueChange={{state.setNote}} />
            </i.Choices>
          </q.Item>
          <q.Previous />
          <q.Next />
        </Questionnaire>
      </template>,
    )
    const q = new HeadlessQuestionnaire('q')
    // it shows @item
    await q.read('activeItem').should.equal('detail')
    // and @checked
    await q.read('isChecked', 'focused').should.be.true()
    // and @value
    await the(q.input()?.value).should.equal('Short')

    await q.choose('focused')
    // @onCheckedChange hears the click
    await the(state.checks).should.eql([false])
    // the host passed false back
    await q.read('isChecked', 'focused').should.be.false()
    state.focused = true
    await settled()
    // the host checks it again
    await q.read('isChecked', 'focused').should.be.true()

    await q.fillIn('long')
    // the host has the last word on @value
    await the(q.input()?.value).should.equal('LONG')

    await q.previous()
    // @onItemChange hears the move
    await the(state.items).should.eql(['prototype'])
    await q.read('activeItem').should.equal('prototype')
    state.item = 'detail'
    await settled()
    // the host moves it
    await q.read('activeItem').should.equal('detail')
    await a11yAudit()
  })

  test('headless: a reset puts back the item and answers it started with', async function () {
    const resets: Event[] = []
    const onReset = (event: Event) => resets.push(event)
    await render(
      <template>
        <Questionnaire @name="q" @items={{STEPS}} @defaultItem="detail" @onReset={{onReset}} as |q|>
          <q.Item @name="prototype" @required={{true}} as |i|>
            <i.Title>Prototype</i.Title>
            <i.Choices>
              <i.Choice @value="delegation" as |c|><c.Input /><c.Label
                >Delegation</c.Label></i.Choice>
            </i.Choices>
          </q.Item>
          <q.Item @name="detail" as |i|>
            <i.Title>Detail</i.Title>
            <i.Choices>
              <i.Choice @value="focused" @defaultChecked={{true}} as |c|>
                <c.Input /><c.Label>Focused</c.Label>
              </i.Choice>
              <i.Choice @value="complete" as |c|><c.Input /><c.Label>Complete</c.Label></i.Choice>
              <i.Input aria-label="A note" @defaultValue="Keep it short" />
            </i.Choices>
          </q.Item>
          <q.Previous />
          <q.Next />
          <q.Submit />
          <button type="reset" data-test-reset>Start over</button>
        </Questionnaire>
      </template>,
    )
    const q = new HeadlessQuestionnaire('q')
    // @defaultItem
    await q.read('activeItem').should.equal('detail')
    // @defaultChecked
    await q.read('isChecked', 'focused').should.be.true()
    // @defaultValue
    await the(q.input()?.value).should.equal('Keep it short')

    await q.choose('complete')
    await q.fillIn('')
    await q.previous()
    await fixture('reset').locate().click()
    // @onReset
    await the(resets).should.have.length(1)
    // back on the item it started on
    await q.read('activeItem').should.equal('detail')
    // with the answers it started with
    await q.read('checked').should.eql(['focused'])
    await the(q.input()?.value).should.equal('Keep it short')
    await a11yAudit()
  })

  test('headless, right to left: ArrowRight goes back and ArrowLeft moves on', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl">
            <Questionnaire @name="q" @items={{STEPS}} @defaultItem="detail" as |q|>
              <q.Item @name="prototype" @required={{true}} as |i|>
                <i.Title>النموذج</i.Title>
                <i.Choices>
                  <i.Choice @value="delegation" @defaultChecked={{true}} as |c|>
                    <c.Input /><c.Label>التفويض</c.Label>
                  </i.Choice>
                </i.Choices>
              </q.Item>
              <q.Item @name="detail" as |i|>
                <i.Title>التفاصيل</i.Title>
                <i.Choices>
                  <i.Choice @value="focused" as |c|><c.Input /><c.Label>مركز</c.Label></i.Choice>
                </i.Choices>
              </q.Item>
              <q.Previous />
              <q.Next />
              <q.Submit />
            </Questionnaire>
          </div>
        </DirectionProvider>
      </template>,
    )
    const q = new HeadlessQuestionnaire('q')
    await q.locate(q.item()).focus()
    // back is ArrowRight
    await q.attributeOf(q.item(), 'aria-keyshortcuts').should.include('ArrowRight')
    await q.press('ArrowLeft')
    // ArrowLeft does not go back
    await q.read('activeItem').should.equal('detail')
    await q.press('ArrowRight')
    // ArrowRight goes back
    await q.read('activeItem').should.equal('prototype')
    await q.press('ArrowLeft')
    // ArrowLeft moves on from an answered item
    await q.read('activeItem').should.equal('detail')
    await a11yAudit()
  })

  test("headless: @as on the parts, and a caller's aria-describedby and aria-keyshortcuts kept", async function () {
    class State {
      @tracked hint = 'hint'
    }
    const state = new State()
    await render(
      <template>
        <p id="hint">Answer for the whole team.</p>
        <p id="other">Or for yourself.</p>
        <Questionnaire @name="q" @items={{STEPS}} as |q|>
          <q.Progress @as="span" />
          <q.Item
            @name="prototype"
            @required={{true}}
            aria-describedby={{state.hint}}
            aria-keyshortcuts="Shift+Slash"
            as |i|
          >
            <i.Title>What should we prototype next?</i.Title>
            <i.Description @as="span">Choose a direction.</i.Description>
            <i.Choices @as="ul">
              <li>
                <i.Choice @value="delegation" as |c|>
                  <c.Input />
                  <c.Label @as="strong">Delegation</c.Label>
                  <c.Shortcut @as="kbd" />
                </i.Choice>
              </li>
            </i.Choices>
            <i.Error @as="span" />
          </q.Item>
          <q.Item @name="detail" as |i|>
            <i.Title>How much detail?</i.Title>
            <i.Choices>
              <i.Choice @value="focused" as |c|><c.Input /><c.Label>Focused</c.Label></i.Choice>
            </i.Choices>
          </q.Item>
          <q.Previous @as="span" />
          <q.Next />
        </Questionnaire>
      </template>,
    )
    const q = new HeadlessQuestionnaire('q')
    await q.tagNameOf(q.own('progress')[0] ?? null).should.equal('span')
    const description = q.partOf('description')!
    await q.tagNameOf(description).should.equal('span')
    await q.tagNameOf(q.partOf('choices')).should.equal('ul')
    await q.tagNameOf(q.choiceLabelPart('delegation')).should.equal('strong')
    await q.tagNameOf(q.button('previous')).should.equal('span')

    // the item's description, then the caller's
    await q.attributeOf(q.item(), 'aria-describedby').should.equal(`${description.id} hint`)
    // the caller's keys, then the item's own
    await q.attributeOf(q.item(), 'aria-keyshortcuts').should.match(/^Shift\+Slash Meta\+Enter/)

    await q.next()
    // unanswered: invalid
    await q.read('isInvalid').should.be.true()
    const error = q.partOf('error')!
    await q.tagNameOf(error).should.equal('span')
    // its error joins in while it is invalid
    await q
      .attributeOf(q.item(), 'aria-describedby')
      .should.equal(`${description.id} ${error.id} hint`)

    state.hint = 'other'
    await settled()
    // the caller's changing ids are merged again
    await q
      .attributeOf(q.item(), 'aria-describedby')
      .should.equal(`${description.id} ${error.id} other`)
    await a11yAudit()
  })
})

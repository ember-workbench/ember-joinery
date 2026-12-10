import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Questionnaire,
  QuestionnaireActions,
  type QuestionnaireItemDefinition,
  type QuestionnaireItemStatus,
} from '@ember-joinery/ember'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { StyledQuestionnaireHarness } from 'test-app/tests/helpers/harnesses/components/questionnaire'
import { the } from '@ember-joinery/test-support'

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

const ITEMS: QuestionnaireItemDefinition[] = [
  {
    name: 'direction',
    required: true,
    choices: [{ value: 'tool-calls' }, { value: 'approvals' }, { value: 'handoffs' }],
  },
  {
    name: 'signals',
    choices: [{ value: 'progress' }, { value: 'decisions' }, { value: 'risks' }],
  },
  { name: 'timing', required: true, choices: [{ value: 'now' }, { value: 'later' }] },
]

/** What the form submitted, by item: every value of each name. */
class Submissions {
  @tracked last: Record<string, string[]> | undefined
  count = 0
  submit = (event: SubmitEvent) => {
    event.preventDefault()
    this.count += 1
    const data = new FormData(event.currentTarget as HTMLFormElement)
    const answers: Record<string, string[]> = {}
    for (const [name, value] of data) (answers[name] ??= []).push(String(value))
    this.last = answers
  }
}

module('Integration | components | questionnaire', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes, slots and ARIA on every part', async function () {
    const submissions = new Submissions()
    await render(
      <template>
        <Questionnaire
          @name="plan"
          @items={{ITEMS}}
          @shortcuts="letters"
          @onSubmit={{submissions.submit}}
          as |q|
        >
          <q.Progress />
          <q.Item @name="direction" @required={{true}} as |i|>
            <i.Title>What should the agent build next?</i.Title>
            <i.Description>Choose a direction or describe another task.</i.Description>
            <i.Choices>
              <i.Choice @value="tool-calls">
                <span>Tool call timeline</span>
                <i.ChoiceDescription>Show what the agent ran.</i.ChoiceDescription>
              </i.Choice>
              <i.Choice @value="approvals">Approval checkpoints</i.Choice>
              <i.Choice @value="handoffs">Sub-agent handoffs</i.Choice>
              <i.Input aria-label="Another agent feature" placeholder="Describe another feature…" />
            </i.Choices>
            <i.Error />
          </q.Item>
          <q.Item @name="signals" @multiple={{true}} as |i|>
            <i.Title>What should every update include?</i.Title>
            <i.Choices>
              <i.Choice @value="progress">Progress</i.Choice>
              <i.Choice @value="decisions">Decisions</i.Choice>
              <i.Choice @value="risks">Risks</i.Choice>
            </i.Choices>
          </q.Item>
          <q.Item @name="timing" @required={{true}} as |i|>
            <i.Title>When should work begin?</i.Title>
            <i.Choices>
              <i.Choice @value="now">Start now</i.Choice>
              <i.Choice @value="later">Later</i.Choice>
            </i.Choices>
          </q.Item>
          <q.Actions>
            <q.Previous />
            <q.Skip />
            <q.Next>Next</q.Next>
            <q.Submit>Save plan</q.Submit>
          </q.Actions>
        </Questionnaire>
      </template>,
    )
    const plan = new StyledQuestionnaireHarness('plan')
    await plan.tagNameOf(plan.form).should.equal('form')
    await plan.classesOf(plan.form).should.include('jn-questionnaire')
    await plan.attributeOf(plan.form, 'data-slot').should.equal('questionnaire')
    // its own validation, not the browser’s
    await plan.attributeOf(plan.form, 'novalidate').should.equal('')
    await plan.attributeOf(plan.form, 'data-shortcuts').should.equal('letters')
    await plan.attributeOf(plan.form, 'data-current').should.equal('1')
    await plan.attributeOf(plan.form, 'data-total').should.equal('3')
    await plan.attributeOf(plan.form, 'data-first').should.equal('')
    await plan.read('itemNames').should.eql(['direction', 'signals', 'timing'])
    // the first item, from @items
    await plan.read('activeItem').should.equal('direction')

    await plan.classesOf(plan.progress).should.include('jn-questionnaire-progress')
    await plan.attributeOf(plan.progress, 'data-slot').should.equal('questionnaire-progress')
    await plan.attributeOf(plan.progress, 'role').should.equal('progressbar')
    await plan.attributeOf(plan.progress, 'aria-label').should.equal('Questionnaire progress')
    await plan.attributeOf(plan.progress, 'aria-live').should.equal('polite')
    await plan.attributeOf(plan.progress, 'aria-valuemin').should.equal('1')
    await plan.attributeOf(plan.progress, 'aria-valuemax').should.equal('3')
    await plan.attributeOf(plan.progress, 'aria-valuenow').should.equal('1')
    await plan.textOf(plan.progress).should.equal('Question 1 of 3')
    await plan.read('progressText').should.equal('Question 1 of 3')

    const item = plan.item('direction')
    await plan.tagNameOf(item).should.equal('fieldset')
    await plan.classesOf(item).should.include('jn-questionnaire-item')
    await plan.attributeOf(item, 'data-slot').should.equal('questionnaire-item')
    await plan.attributeOf(item, 'tabindex').should.equal('-1')
    await plan.attributeOf(item, 'data-active').should.equal('')
    await plan.attributeOf(item, 'data-required').should.equal('')
    await plan.attributeOf(item, 'data-status').should.equal('unanswered')
    await plan.attributeOf(item, 'hidden').should.be.null()
    await plan.attributeOf(plan.item('signals'), 'hidden').should.not.be.null()
    await plan.attributeOf(plan.item('signals'), 'inert').should.not.be.null()
    await plan.attributeOf(plan.item('signals'), 'data-multiple').should.not.be.null()
    await plan.classesOf(plan.legend('direction')).should.include('jn-questionnaire-title')
    await plan.classesOf(plan.legend('direction')).should.include('jn-font-heading')
    await plan
      .attributeOf(plan.legend('direction'), 'data-slot')
      .should.equal('questionnaire-title')
    await plan.read('title').should.equal('What should the agent build next?')
    // the description describes the item
    await plan.read('describedBy').should.equal('Choose a direction or describe another task.')
    // no error until it is invalid
    await plan.read('error').should.equal('')

    const choice = plan.choice('tool-calls')
    await plan.tagNameOf(choice).should.equal('label')
    await plan.classesOf(choice).should.include('jn-questionnaire-choice')
    await plan.classesOf(choice).should.include('group/questionnaire-choice')
    await plan.attributeOf(choice, 'data-slot').should.equal('questionnaire-choice')
    await plan.attributeOf(choice, 'data-type').should.equal('radio')
    await plan.attributeOf(choice, 'data-unchecked').should.equal('')
    await plan.attributeOf(choice, 'data-shortcut').should.equal('A')
    await plan
      .classesOf(plan.choiceInput('tool-calls'))
      .should.include('jn-questionnaire-choice-input')
    await plan.attributeOf(plan.choiceInput('tool-calls'), 'type').should.equal('radio')
    await plan.attributeOf(plan.choiceInput('tool-calls'), 'name').should.equal('direction')
    await plan.attributeOf(plan.choiceInput('tool-calls'), 'value').should.equal('tool-calls')
    await plan.attributeOf(plan.choiceInput('tool-calls'), 'aria-keyshortcuts').should.equal('A')
    // not with a freeform answer beside it
    await plan.attributeOf(plan.choiceInput('tool-calls'), 'required').should.be.null()
    await plan
      .attributeOf(plan.slot('questionnaire-choice-indicator', choice), 'aria-hidden')
      .should.equal('true')
    await plan.locate(plan.slot('questionnaire-choice-description', choice)).should.not.be.absent()
    await plan.read('shortcut', 'tool-calls').should.equal('A')
    await plan.read('shortcut', 'handoffs').should.equal('C')
    await plan.read('choices').should.eql(['tool-calls', 'approvals', 'handoffs'])
    await plan.classesOf(plan.input()).should.include('jn-questionnaire-input')
    await plan.attributeOf(plan.input(), 'data-slot').should.equal('questionnaire-input')
    // outside the form until it is the answer
    await plan.attributeOf(plan.input(), 'form').should.equal('')
    await plan.attributeOf(plan.input(), 'name').should.be.null()
    await plan.attributeOf(plan.input(), 'data-empty').should.equal('')
    await plan
      .classesOf(plan.input()!.parentElement)
      .should.include('jn-questionnaire-input-wrapper')

    const next = plan.button('next')
    await plan.classesOf(next).should.include('jn-button')
    await plan.classesOf(next).should.include('jn-button-variant-default')
    await plan.classesOf(next).should.include('jn-questionnaire-next')
    await plan.attributeOf(next, 'data-slot').should.equal('questionnaire-next')
    await plan.attributeOf(next, 'data-variant').should.equal('default')
    await plan.attributeOf(next, 'data-size').should.equal('default')
    await plan.attributeOf(next, 'type').should.equal('button')
    await plan.attributeOf(next, 'aria-keyshortcuts').should.equal('Enter')
    await plan.textOf(next).should.equal('Next')
    await plan.classesOf(plan.button('previous')).should.include('jn-button-variant-outline')
    await plan.textOf(plan.button('previous')).should.equal('Previous')
    await plan.attributeOf(plan.button('submit'), 'type').should.equal('submit')
    await plan.textOf(plan.button('submit')).should.equal('Save plan')
    // no Previous on the first item
    await plan.read('canGoBack').should.be.false()
    // no Skip on a required item
    await plan.read('canSkip').should.be.false()
    await plan.read('canGoNext').should.be.true()
    // Submit only on the last
    await plan.read('canSubmit').should.be.false()
    await plan.attributeOf(plan.button('previous'), 'aria-hidden').should.equal('true')
    await plan.attributeOf(plan.button('previous'), 'inert').should.not.be.null()
    await plan
      .classesOf(plan.slot('questionnaire-actions'))
      .should.include('jn-questionnaire-actions')
    await a11yAudit()
  })

  test('the style sheet styles it: bordered rows, round radios, square checkboxes, a grid of actions', async function () {
    await render(
      <template>
        <div style="width: 448px">
          <Questionnaire @name="q" @items={{ITEMS}} @defaultItem="signals" as |q|>
            <q.Item @name="direction" @required={{true}} as |i|>
              <i.Title>Direction</i.Title>
              <i.Choices><i.Choice @value="tool-calls">Tool calls</i.Choice></i.Choices>
            </q.Item>
            <q.Item @name="signals" @multiple={{true}} as |i|>
              <i.Title>Signals</i.Title>
              <i.Description>Select all that apply.</i.Description>
              <i.Choices>
                <i.Choice @value="progress">Progress</i.Choice>
                <i.Choice @value="decisions">Decisions</i.Choice>
              </i.Choices>
            </q.Item>
            <q.Item @name="timing" @required={{true}} as |i|>
              <i.Title>Timing</i.Title>
              <i.Choices><i.Choice @value="now">Now</i.Choice></i.Choices>
            </q.Item>
            <q.Actions>
              <q.Previous />
              <q.Skip />
              <q.Next />
              <q.Submit />
            </q.Actions>
          </Questionnaire>
        </div>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    // @defaultItem
    await q.read('activeItem').should.equal('signals')
    await q.styleOf(q.form, 'display').should.equal('flex')
    await q.styleOf(q.form, 'flex-direction').should.equal('column')
    // gap-4
    await q.styleOf(q.form, 'row-gap').should.equal('16px')

    await q.styleOf(q.item(), 'display').should.equal('flex')
    await q.styleOf(q.item(), 'row-gap').should.equal('16px')
    // a fieldset without its border
    await q.styleOf(q.item(), 'border-top-width').should.equal('0px')
    await q.styleOf(q.item(), 'padding-top').should.equal('0px')

    await q.styleOf(q.choice('progress').parentElement!, 'display').should.equal('grid')
    // gap-2
    await q.styleOf(q.choice('progress').parentElement!, 'row-gap').should.equal('8px')

    await q.styleOf(q.choice('progress'), 'display').should.equal('flex')
    await q.styleOf(q.choice('progress'), 'border-top-width').should.equal('1px')
    // rounded-lg
    await q.styleOf(q.choice('progress'), 'border-top-left-radius').should.equal('10px')
    // min-h-11: a touch target
    await the(px(await q.styleOf(q.choice('progress'), 'min-height'))).should.equal(44)
    await q.styleOf(q.choice('progress'), 'cursor').should.equal('pointer')
    // px-3
    await q.styleOf(q.choice('progress'), 'padding-inline-start').should.equal('12px')

    // the native control is invisible…
    await q.styleOf(q.choiceInput('progress'), 'opacity').should.equal('0')
    // …over the whole row
    await q.styleOf(q.choiceInput('progress'), 'position').should.equal('absolute')
    const indicator = q.slot('questionnaire-choice-indicator', q.choice('progress'))!
    // size-4
    await the(px(await q.styleOf(indicator, 'width'))).should.equal(16)
    // a checkbox: rounded-[4px]
    await q.styleOf(indicator, 'border-top-left-radius').should.equal('4px')
    const check = q.icon(indicator)!
    // the check shows once checked
    await q.styleOf(check, 'display').should.equal('none')

    await q.choose('progress')
    // checked: the check shows
    await q.styleOf(check, 'display').should.equal('block')
    // data-checked:bg-muted
    await q
      .styleOf(q.choice('progress'), 'background-color')
      .should.not.equal(await q.styleOf(q.choice('decisions'), 'background-color'))

    await q.styleOf(q.slot('questionnaire-actions')!, 'display').should.equal('grid')
    // gap-2
    await q.styleOf(q.slot('questionnaire-actions')!, 'column-gap').should.equal('8px')
    // the suite runs at a desktop width (testem opens a 1440px window)
    await the(window.matchMedia('(width >= 40rem)').matches).should.be.true()
    // from sm up, the sheet's sm:min-h-8 beats the inline min-h-11, as in upstream's class order
    await the(px(await q.styleOf(q.slot('questionnaire-actions')!, 'min-height'))).should.equal(32)
    const previous = await q.boxOf(q.button('previous'))
    const next = await q.boxOf(q.button('next'))
    // Previous at the start, Next at the end
    await the(previous.left < next.left).should.be.true()
    // hidden: no space
    await q.styleOf(q.button('submit'), 'display').should.equal('none')
    await a11yAudit()
  })

  test('a single answer: choose, move on, go back, and submit the answers', async function () {
    const submissions = new Submissions()
    await render(
      <template>
        <Questionnaire @name="q" @items={{ITEMS}} @onSubmit={{submissions.submit}} as |q|>
          <q.Progress />
          <q.Item @name="direction" @required={{true}} as |i|>
            <i.Title>Direction</i.Title>
            <i.Choices>
              <i.Choice @value="tool-calls">Tool calls</i.Choice>
              <i.Choice @value="approvals">Approvals</i.Choice>
            </i.Choices>
            <i.Error />
          </q.Item>
          <q.Item @name="signals" @multiple={{true}} as |i|>
            <i.Title>Signals</i.Title>
            <i.Choices>
              <i.Choice @value="progress">Progress</i.Choice>
              <i.Choice @value="risks">Risks</i.Choice>
            </i.Choices>
          </q.Item>
          <q.Item @name="timing" @required={{true}} as |i|>
            <i.Title>Timing</i.Title>
            <i.Choices><i.Choice @value="now">Now</i.Choice></i.Choices>
          </q.Item>
          <q.Actions>
            <q.Previous />
            <q.Skip />
            <q.Next />
            <q.Submit />
          </q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    await q.choose('approvals')
    await q.read('isChecked', 'approvals').should.be.true()
    await q.read('status').should.equal('answered')
    await q.attributeOf(q.choice('approvals'), 'data-checked').should.equal('')
    await q.attributeOf(q.choiceInput('approvals'), 'aria-keyshortcuts').should.equal('Enter')

    await q.choose('tool-calls')
    // one answer: choosing another replaces it
    await q.read('checked').should.eql(['tool-calls'])

    await q.next()
    await q.read('activeItem').should.equal('signals')
    await q.read('progressText').should.equal('Question 2 of 3')
    // focus moves to the item it moved to
    await q.read('isItemFocused').should.be.true()
    await q.read('canGoBack').should.be.true()
    // an optional item can be skipped
    await q.read('canSkip').should.be.true()

    await q.choose('progress')
    await q.choose('risks')
    // several answers
    await q.read('checked').should.eql(['progress', 'risks'])
    await q.attributeOf(q.choiceInput('risks'), 'type').should.equal('checkbox')

    await q.previous()
    await q.read('activeItem').should.equal('direction')
    // answers stay as they were
    await q.read('isChecked', 'tool-calls').should.be.true()
    await q.next()
    await q.next()
    await q.read('activeItem').should.equal('timing')
    await q.read('canSubmit').should.be.true()
    await q.read('canGoNext').should.be.false()
    await q.choose('now')
    await q.submit()
    await the(submissions.count).should.equal(1)
    await the(submissions.last).should.eql({
      direction: ['tool-calls'],
      signals: ['progress', 'risks'],
      timing: ['now'],
    })
    await a11yAudit()
  })

  test('an item must be answered (or skipped) before moving on: it shows its error', async function () {
    const submissions = new Submissions()
    await render(
      <template>
        <Questionnaire @name="q" @items={{ITEMS}} @onSubmit={{submissions.submit}} as |q|>
          <q.Item @name="direction" @required={{true}} as |i|>
            <i.Title>Direction</i.Title>
            <i.Description>Pick one.</i.Description>
            <i.Choices>
              <i.Choice @value="tool-calls">Tool calls</i.Choice>
              <i.Choice @value="approvals">Approvals</i.Choice>
            </i.Choices>
            <i.Error />
          </q.Item>
          <q.Item @name="signals" @multiple={{true}} as |i|>
            <i.Title>Signals</i.Title>
            <i.Choices><i.Choice @value="progress">Progress</i.Choice></i.Choices>
            <i.Error />
          </q.Item>
          <q.Item @name="timing" @required={{true}} as |i|>
            <i.Title>Timing</i.Title>
            <i.Choices><i.Choice @value="now">Now</i.Choice></i.Choices>
            <i.Error @message="Pick a time." />
          </q.Item>
          <q.Actions>
            <q.Previous />
            <q.Skip />
            <q.Next />
            <q.Submit />
          </q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    await q.next()
    // it stays
    await q.read('activeItem').should.equal('direction')
    await q.read('isInvalid').should.be.true()
    await q.read('error').should.equal('Choose an answer to continue.')
    const error = q.slot('questionnaire-error', q.item())!
    await q.attributeOf(error, 'role').should.equal('alert')
    await q.classesOf(error).should.include('jn-questionnaire-error')
    // the error describes the item while it is invalid
    await q.read('describedBy').should.equal('Pick one. Choose an answer to continue.')
    // focus goes to the first answer
    await q.isFocusedAt(q.choiceInput('tool-calls')).should.be.true()
    await q.attributeOf(q.choiceInput('tool-calls'), 'aria-invalid').should.equal('true')
    await q.attributeOf(q.choice('tool-calls'), 'data-invalid').should.equal('')

    await q.choose('approvals')
    // answering it makes it valid
    await q.read('isInvalid').should.be.false()
    await q.read('error').should.equal('')
    await q.next()

    await q.next()
    // an optional item is no different…
    await q.read('activeItem').should.equal('signals')
    // …but says it can be skipped
    await q.read('error').should.equal('Choose an answer or skip this question.')
    await q.skip()
    await q.read('activeItem').should.equal('timing')
    await q.read('status', 'signals').should.equal('skipped')

    await q.submit()
    // an invalid item stops the submit
    await the(submissions.count).should.equal(0)
    // @message
    await q.read('error').should.equal('Pick a time.')
    await a11yAudit()
  })

  test('submitting with an invalid item moves back to it and focuses its answer', async function () {
    const submissions = new Submissions()
    const items: QuestionnaireItemDefinition[] = [
      { name: 'one', required: true },
      { name: 'two', required: true },
    ]
    class State {
      @tracked item = 'two'
      setItem = (item: string) => (this.item = item)
    }
    const state = new State()
    await render(
      <template>
        <Questionnaire
          @name="q"
          @items={{items}}
          @item={{state.item}}
          @onItemChange={{state.setItem}}
          @onSubmit={{submissions.submit}}
          as |q|
        >
          <q.Item @name="one" @required={{true}} as |i|>
            <i.Title>One</i.Title>
            <i.Choices><i.Choice @value="a">A</i.Choice></i.Choices>
            <i.Error />
          </q.Item>
          <q.Item @name="two" @required={{true}} as |i|>
            <i.Title>Two</i.Title>
            <i.Choices><i.Choice @value="b">B</i.Choice></i.Choices>
          </q.Item>
          <q.Actions><q.Previous /><q.Next /><q.Submit /></q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    // controlled: @item
    await q.read('activeItem').should.equal('two')
    await q.choose('b')
    await q.submit()
    await the(submissions.count).should.equal(0)
    // it asks the host to move to the invalid item
    await the(state.item).should.equal('one')
    await q.read('activeItem').should.equal('one')
    await q.read('error').should.equal('Choose an answer to continue.')
    await q.isFocusedAt(q.choiceInput('a')).should.be.true()

    state.item = 'two'
    await settled()
    // the host moving it focuses the new item too
    await q.read('isItemFocused', 'two').should.be.true()
    await a11yAudit()
  })

  test('a freeform answer takes over from a fixed one, and only then submits', async function () {
    const submissions = new Submissions()
    const items = [{ name: 'approach', required: true }]
    await render(
      <template>
        <Questionnaire @name="q" @items={{items}} @onSubmit={{submissions.submit}} as |q|>
          <q.Item @name="approach" @required={{true}} as |i|>
            <i.Title>Approach</i.Title>
            <i.Choices>
              <i.Choice @value="incremental">Small steps</i.Choice>
              <i.Input aria-label="Another approach" />
            </i.Choices>
            <i.Error />
          </q.Item>
          <q.Actions><q.Submit /></q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    await q.choose('incremental')
    await q.fillIn('Pair with the team')
    // typing an answer unchecks the fixed one
    await q.read('isChecked', 'incremental').should.be.false()
    await q.attributeOf(q.input(), 'name').should.equal('approach')
    await q.attributeOf(q.input(), 'form').should.be.null()
    await q.attributeOf(q.input(), 'data-filled').should.equal('')
    await q.read('status').should.equal('answered')
    await q.submit()
    await the(submissions.last).should.eql({ approach: ['Pair with the team'] })

    await q.choose('incremental')
    await q.attributeOf(q.input(), 'name').should.be.null()
    await q.attributeOf(q.input(), 'form').should.equal('')
    // its text stays, out of the form
    await the(q.input()!.value).should.equal('Pair with the team')
    await q.submit()
    await the(submissions.last).should.eql({ approach: ['incremental'] })

    await q.fillIn('')
    // clearing it leaves the fixed answer
    await q.read('status').should.equal('answered')
    await a11yAudit()
  })

  test('skipping an optional item clears it, reports its status, and on the last item submits', async function () {
    const submissions = new Submissions()
    const items = [{ name: 'task', required: true }, { name: 'constraints' }]
    const statuses: QuestionnaireItemStatus[] = []
    const onStatusChange = (status: QuestionnaireItemStatus) => statuses.push(status)
    await render(
      <template>
        <Questionnaire @name="q" @items={{items}} @onSubmit={{submissions.submit}} as |q|>
          <q.Item @name="task" @required={{true}} as |i|>
            <i.Title>Task</i.Title>
            <i.Choices><i.Choice @value="fix">Fix</i.Choice></i.Choices>
          </q.Item>
          <q.Item @name="constraints" @onStatusChange={{onStatusChange}} as |i|>
            <i.Title>Constraints</i.Title>
            <i.Choices>
              <i.Choice @value="no-deps">No dependencies</i.Choice>
              <i.Input aria-label="Another constraint" />
            </i.Choices>
          </q.Item>
          <q.Actions><q.Previous /><q.Skip /><q.Next /><q.Submit /></q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    await q.choose('fix')
    await q.next()
    await q.choose('no-deps')
    await the(statuses).should.eql(['answered'])
    await q.skip()
    await the(statuses).should.eql(['answered', 'skipped'])
    await q.read('status').should.equal('skipped')
    // its answer is cleared
    await q.read('isChecked', 'no-deps').should.be.false()
    // and left out of the form
    await q.attributeOf(q.choiceInput('no-deps'), 'name').should.be.null()
    // skipping the last item submits
    await the(submissions.count).should.equal(1)
    // without the skipped answer
    await the(submissions.last).should.eql({ task: ['fix'] })

    await q.choose('no-deps')
    // answering it again undoes the skip
    await q.read('status').should.equal('answered')
    await the(statuses).should.eql(['answered', 'skipped', 'answered'])
    await a11yAudit()
  })

  test('the keyboard: arrows move between answers and items, Enter confirms, shortcuts pick', async function () {
    const submissions = new Submissions()
    await render(
      <template>
        <Questionnaire
          @name="q"
          @items={{ITEMS}}
          @shortcuts="letters"
          @onSubmit={{submissions.submit}}
          as |q|
        >
          <q.Item @name="direction" @required={{true}} as |i|>
            <i.Title>Direction</i.Title>
            <i.Choices>
              <i.Choice @value="tool-calls">Tool calls</i.Choice>
              <i.Choice @value="approvals">Approvals</i.Choice>
              <i.Choice @value="handoffs">Handoffs</i.Choice>
              <i.Input aria-label="Another feature" />
            </i.Choices>
          </q.Item>
          <q.Item @name="signals" @multiple={{true}} as |i|>
            <i.Title>Signals</i.Title>
            <i.Choices>
              <i.Choice @value="progress">Progress</i.Choice>
              <i.Choice @value="decisions">Decisions</i.Choice>
              <i.Choice @value="risks">Risks</i.Choice>
            </i.Choices>
          </q.Item>
          <q.Item @name="timing" @required={{true}} as |i|>
            <i.Title>Timing</i.Title>
            <i.Choices>
              <i.Choice @value="now">Now</i.Choice>
              <i.Choice @value="later">Later</i.Choice>
            </i.Choices>
          </q.Item>
          <q.Actions><q.Previous /><q.Skip /><q.Next /><q.Submit /></q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    await q.locate(q.item()).focus()
    await q
      .attributeOf(q.item(), 'aria-keyshortcuts')
      .should.equal('Meta+Enter Control+Enter ArrowUp ArrowDown')
    // ArrowDown from the item…
    await the(await q.press('ArrowDown')).should.be.true()
    // …goes to the first answer
    await q.isFocusedAt(q.choiceInput('tool-calls')).should.be.true()
    // and a radio picks itself
    await q.read('isChecked', 'tool-calls').should.be.true()

    await q.focusChoice('handoffs')
    // from the last radio, ArrowDown…
    await the(await q.press('ArrowDown')).should.be.true()
    // …reaches the freeform answer
    await q.isFocusedAt(q.input()).should.be.true()
    // from an empty freeform answer, it wraps
    await the(await q.press('ArrowDown')).should.be.true()
    await q.isFocusedAt(q.choiceInput('tool-calls')).should.be.true()

    // a shortcut letter, in any case
    await the(await q.press('c')).should.be.true()
    await q.read('isChecked', 'handoffs').should.be.true()
    await q.isFocusedAt(q.choiceInput('handoffs')).should.be.true()

    // Enter on a checked answer confirms the item
    await the(await q.press('Enter')).should.be.true()
    await q.read('activeItem').should.equal('signals')
    await q.read('isItemFocused').should.be.true()
    await q.attributeOf(q.item(), 'aria-keyshortcuts').should.include('ArrowLeft')

    // ArrowRight on an unanswered item…
    await the(await q.press('ArrowRight')).should.be.true()
    // …does nothing
    await q.read('activeItem').should.equal('signals')
    await the(await q.press('b')).should.be.true()
    await q.read('checked').should.eql(['decisions'])
    // shortcuts toggle checkboxes
    await the(await q.press('a')).should.be.true()
    await q.read('checked').should.eql(['progress', 'decisions'])
    // an answered item: ArrowRight moves on
    await the(await q.press('ArrowRight')).should.be.true()
    await q.read('activeItem').should.equal('timing')
    // ArrowLeft goes back
    await the(await q.press('ArrowLeft')).should.be.true()
    await q.read('activeItem').should.equal('signals')
    await q.press('ArrowRight')

    await q.read('activeItem').should.equal('timing')
    await q.locate(q.item()).focus()
    // Meta+Enter confirms…
    await the(await q.press('Enter', { metaKey: true })).should.be.true()
    // …once the item is valid
    await q.read('isInvalid').should.be.true()
    await q.press('b')
    // Control+Enter on the last…
    await the(await q.press('Enter', { ctrlKey: true })).should.be.true()
    // …submits
    await the(submissions.count).should.equal(1)
    await the(submissions.last?.['timing']).should.eql(['later'])
    await a11yAudit()
  })

  test('right to left, ArrowRight goes back and ArrowLeft moves on', async function () {
    const items = [
      { name: 'one', required: true },
      { name: 'two', required: true },
      { name: 'three', required: true },
    ]
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl">
            <Questionnaire @name="q" @items={{items}} @defaultItem="two" as |q|>
              {{#each items as |item|}}
                <q.Item @name={{item.name}} @required={{true}} as |i|>
                  <i.Title>{{item.name}}</i.Title>
                  <i.Choices><i.Choice @value="yes">نعم</i.Choice></i.Choices>
                </q.Item>
              {{/each}}
              <q.Actions><q.Previous /><q.Next /><q.Submit /></q.Actions>
            </Questionnaire>
          </div>
        </DirectionProvider>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    // between the first and last: Previous and Next show
    await q.read('activeItem').should.equal('two')
    const actions = await q.boxOf(q.slot('questionnaire-actions'))
    const previous = await q.boxOf(q.button('previous'))
    const next = await q.boxOf(q.button('next'))
    // both buttons show
    await the(previous.width > 0 && next.width > 0).should.be.true()
    // the grid mirrors: Previous on the right, Next on its left
    await the(previous.left > next.right).should.be.true()
    // Previous at the inline start, the right edge
    await the(Math.abs(actions.right - previous.right) < 1).should.be.true()
    // Next at the inline end, the left edge
    await the(Math.abs(next.left - actions.left) < 1).should.be.true()

    await q.choose('yes')
    await q.locate(q.item()).focus()
    // back is ArrowRight, forward ArrowLeft
    await q.attributeOf(q.item(), 'aria-keyshortcuts').should.include('ArrowRight ArrowLeft')
    await q.press('ArrowLeft')
    // ArrowLeft moves on
    await q.read('activeItem').should.equal('three')
    await q.press('ArrowRight')
    await q.press('ArrowRight')
    // ArrowRight goes back
    await q.read('activeItem').should.equal('one')
    await q.styleOf(q.choice('yes'), 'text-align').should.equal('start')
    await a11yAudit()
  })

  test('numbers for shortcuts, and none: no keys shown', async function () {
    class State {
      @tracked shortcuts: 'letters' | 'numbers' | undefined = 'numbers'
    }
    const state = new State()
    const items = [{ name: 'action', required: true, choices: [{ value: 'a' }, { value: 'b' }] }]
    await render(
      <template>
        <Questionnaire @name="q" @items={{items}} @shortcuts={{state.shortcuts}} as |q|>
          <q.Item @name="action" @required={{true}} as |i|>
            <i.Title>Action</i.Title>
            <i.Choices>
              <i.Choice @value="a">Inspect</i.Choice>
              <i.Choice @value="b">Patch</i.Choice>
            </i.Choices>
          </q.Item>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    await q.read('shortcut', 'b').should.equal('2')
    const key = q.slot('questionnaire-choice-shortcut', q.choice('b'))!
    // inline-flex, blockified in the row
    await q.styleOf(key, 'display').should.equal('flex')
    // size-5
    await the(px(await q.styleOf(key, 'width'))).should.equal(20)
    await q.attributeOf(key, 'aria-hidden').should.equal('true')
    await q.locate(q.item()).focus()
    await q.press('2')
    await q.read('isChecked', 'b').should.be.true()

    state.shortcuts = undefined
    await settled()
    await q.read('shortcut', 'b').should.equal(null)
    await q.styleOf(key, 'display').should.equal('none')
    // no shortcut, no key
    await the(await q.press('1')).should.be.false()
    await a11yAudit()
  })

  test('defaults, and a reset that puts them back', async function () {
    const submissions = new Submissions()
    const resets: Event[] = []
    const onReset = (event: Event) => resets.push(event)
    const items = [
      { name: 'change', required: true },
      { name: 'verification', required: true },
      { name: 'notes' },
    ]
    await render(
      <template>
        <Questionnaire
          @name="q"
          @items={{items}}
          @defaultItem="verification"
          @onReset={{onReset}}
          @onSubmit={{submissions.submit}}
          as |q|
        >
          <q.Item @name="change" @required={{true}} as |i|>
            <i.Title>Change</i.Title>
            <i.Choices>
              <i.Choice @value="incremental" @defaultChecked={{true}}>Incremental</i.Choice>
              <i.Choice @value="cutover">Cutover</i.Choice>
            </i.Choices>
          </q.Item>
          <q.Item @name="verification" @multiple={{true}} @required={{true}} as |i|>
            <i.Title>Verification</i.Title>
            <i.Choices>
              <i.Choice @value="tests" @defaultChecked={{true}}>Tests</i.Choice>
              <i.Choice @value="typecheck" @defaultChecked={{true}}>Typecheck</i.Choice>
              <i.Choice @value="manual">Manual</i.Choice>
            </i.Choices>
          </q.Item>
          <q.Item @name="notes" as |i|>
            <i.Title>Notes</i.Title>
            <i.Input aria-label="Saved note" @defaultValue="Keep the API stable." />
          </q.Item>
          <q.Actions>
            <button type="reset" data-test-reset>Reset changes</button>
            <q.Previous />
            <q.Next />
            <q.Submit />
          </q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    await q.read('activeItem').should.equal('verification')
    // defaultChecked
    await q.read('checked').should.eql(['tests', 'typecheck'])
    await q.read('status').should.equal('answered')
    await q.read('checked', 'change').should.eql(['incremental'])
    await the(q.input('notes')!.value).should.equal('Keep the API stable.')
    // a default answer is in the form
    await q.attributeOf(q.input('notes'), 'name').should.equal('notes')

    await q.choose('manual')
    await q.choose('tests')
    await q.next()
    await q.fillIn('')
    await q.read('status', 'notes').should.equal('unanswered')

    await new FixtureHarness('reset').locate().click()
    // @onReset
    await the(resets).should.have.length(1)
    // back to the item it started on
    await q.read('activeItem').should.equal('verification')
    // and the answers it started with
    await q.read('checked').should.eql(['tests', 'typecheck'])
    await the(q.input('notes')!.value).should.equal('Keep the API stable.')
    await q.read('status', 'notes').should.equal('answered')
    await q.next()
    await q.submit()
    await the(submissions.last).should.eql({
      change: ['incremental'],
      verification: ['tests', 'typecheck'],
      notes: ['Keep the API stable.'],
    })
    await a11yAudit()
  })

  test('a disabled item is passed over and not submitted', async function () {
    const submissions = new Submissions()
    class State {
      @tracked runtime = 'local'
      get items(): QuestionnaireItemDefinition[] {
        return [
          { name: 'runtime', required: true },
          { name: 'environment', required: true, disabled: this.runtime !== 'cloud' },
          { name: 'approval', required: true },
        ]
      }
      get isLocal() {
        return this.runtime === 'local'
      }
      get isCloud() {
        return this.runtime === 'cloud'
      }
      local = () => (this.runtime = 'local')
      cloud = () => (this.runtime = 'cloud')
    }
    const state = new State()
    await render(
      <template>
        <Questionnaire @name="q" @items={{state.items}} @onSubmit={{submissions.submit}} as |q|>
          <q.Progress />
          <q.Item @name="runtime" @required={{true}} as |i|>
            <i.Title>Runtime</i.Title>
            <i.Choices>
              <i.Choice @value="local" @checked={{state.isLocal}} @onCheckedChange={{state.local}}>
                Local
              </i.Choice>
              <i.Choice @value="cloud" @checked={{state.isCloud}} @onCheckedChange={{state.cloud}}>
                Cloud
              </i.Choice>
            </i.Choices>
          </q.Item>
          <q.Item @name="environment" @required={{true}} @disabled={{state.isLocal}} as |i|>
            <i.Title>Environment</i.Title>
            <i.Choices><i.Choice @value="preview">Preview</i.Choice></i.Choices>
          </q.Item>
          <q.Item @name="approval" @required={{true}} as |i|>
            <i.Title>Approval</i.Title>
            <i.Choices><i.Choice @value="writes">Before writing</i.Choice></i.Choices>
          </q.Item>
          <q.Actions><q.Previous /><q.Next /><q.Submit /></q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    // controlled: @checked
    await q.read('isChecked', 'local').should.be.true()
    await q.read('status').should.equal('answered')
    // the disabled item is left out
    await q.read('progressText').should.equal('Question 1 of 2')
    await q.read('isDisabled', 'environment').should.be.true()
    await q.next()
    // Next passes it
    await q.read('activeItem').should.equal('approval')

    await q.previous()
    await q.choose('cloud')
    // @onCheckedChange
    await the(state.runtime).should.equal('cloud')
    await q.read('isChecked', 'cloud').should.be.true()
    await q.read('progressText').should.equal('Question 1 of 3')
    await q.next()
    await q.read('activeItem').should.equal('environment')
    await q.choose('preview')
    await q.next()
    await q.choose('writes')
    await q.submit()
    await the(submissions.last).should.eql({
      runtime: ['cloud'],
      environment: ['preview'],
      approval: ['writes'],
    })

    await q.previous()
    await q.previous()
    await q.choose('local')
    await q.next()
    await q.submit()
    // a disabled item is not submitted
    await the(submissions.last).should.eql({ runtime: ['local'], approval: ['writes'] })
    await a11yAudit()
  })

  test('your own validation: @invalid and @message', async function () {
    class State {
      @tracked error: string | undefined = 'Public answers need enough context.'
      clear = () => (this.error = undefined)
    }
    const state = new State()
    const items = [{ name: 'detail', required: true }]
    await render(
      <template>
        <Questionnaire @name="q" @items={{items}} as |q|>
          <q.Item @name="detail" @required={{true}} @invalid={{if state.error true false}} as |i|>
            <i.Title>Detail</i.Title>
            <i.Choices>
              <i.Choice @value="summary" @defaultChecked={{true}} @onCheckedChange={{state.clear}}>
                Summary
              </i.Choice>
              <i.Choice @value="complete" @onCheckedChange={{state.clear}}>Complete</i.Choice>
            </i.Choices>
            <i.Error @message={{state.error}} />
          </q.Item>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    // @invalid, though answered
    await q.read('isInvalid').should.be.true()
    await q.read('error').should.equal('Public answers need enough context.')
    await q.choose('complete')
    await q.read('isInvalid').should.be.false()
    await q.read('error').should.equal('')
    await a11yAudit()
  })

  test('navigation state: a disabled Next, its status, and a variant', async function () {
    class State {
      @tracked status: QuestionnaireItemStatus = 'unanswered'
      setStatus = (status: QuestionnaireItemStatus) => (this.status = status)
      get unanswered() {
        return this.status === 'unanswered'
      }
    }
    const state = new State()
    const items = [
      { name: 'one', required: true },
      { name: 'two', required: true },
    ]
    await render(
      <template>
        <Questionnaire @name="q" @items={{items}} as |q|>
          <q.Item @name="one" @required={{true}} @onStatusChange={{state.setStatus}} as |i|>
            <i.Title>One</i.Title>
            <i.Choices><i.Choice @value="a">A</i.Choice></i.Choices>
          </q.Item>
          <q.Item @name="two" @required={{true}} as |i|>
            <i.Title>Two</i.Title>
            <i.Choices><i.Choice @value="b">B</i.Choice></i.Choices>
          </q.Item>
          <QuestionnaireActions>
            <q.Next @disabled={{state.unanswered}} @variant="secondary" @size="sm" />
          </QuestionnaireActions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    const next = q.button('next')
    await the(next.disabled).should.be.true()
    await q.attributeOf(next, 'data-status').should.equal('unanswered')
    await q.attributeOf(next, 'data-variant').should.equal('secondary')
    await q.attributeOf(next, 'data-size').should.equal('sm')
    await q.classesOf(next).should.include('jn-button-variant-secondary')
    await q.classesOf(next).should.include('jn-button-size-sm')
    // no Enter while disabled
    await q.attributeOf(next, 'aria-keyshortcuts').should.be.null()
    await q.choose('a')
    await the(next.disabled).should.be.false()
    await q.attributeOf(next, 'data-status').should.equal('answered')
    await q.next()
    await q.read('activeItem').should.equal('two')
    await a11yAudit()
  })

  test('a custom progress, and the title on your own element', async function () {
    const items = [{ name: 'task', required: true }, { name: 'output' }]
    const format = (current: number, total: number) => `Checkpoint ${current} of ${total}`
    await render(
      <template>
        <Questionnaire @name="q" @items={{items}} as |q|>
          <q.Progress @formatValue={{format}} as |p|>
            <span data-test-steps>{{p.current}} / {{p.total}}</span>
          </q.Progress>
          <q.Item @name="task" @required={{true}} aria-labelledby="task-title" as |i|>
            <h3 id="task-title" {{i.title}}>What should the agent work on?</h3>
            <p {{i.description}}>Choose the task.</p>
            <i.Choices><i.Choice @value="fix">Fix</i.Choice></i.Choices>
          </q.Item>
          <q.Item @name="output" as |i|>
            <i.Title>Output</i.Title>
            <i.Choices><i.Choice @value="summary">Summary</i.Choice></i.Choices>
          </q.Item>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    await new FixtureHarness('steps').textOf().should.equal('1 / 2')
    // @formatValue
    await q.read('progressText').should.equal('Checkpoint 1 of 2')
    const title = q.partIn('title')!
    await q.classesOf(title).should.include('jn-questionnaire-title')
    await q.attributeOf(title, 'data-slot').should.equal('questionnaire-title')
    await q.read('title').should.equal('What should the agent work on?')
    // a description of your own, named
    await q.read('describedBy').should.equal('Choose the task.')
    // the title rule styles your element
    await q.styleOf(title, 'font-weight').should.equal('500')
    await a11yAudit()
  })

  test('without @items, the rendered items are stepped through in order', async function () {
    await render(
      <template>
        <Questionnaire @name="q" as |q|>
          <q.Progress />
          <q.Item @name="first" @required={{true}} as |i|>
            <i.Title>First</i.Title>
            <i.Choices><i.Choice @value="a">A</i.Choice></i.Choices>
          </q.Item>
          <q.Item @name="second" @required={{true}} as |i|>
            <i.Title>Second</i.Title>
            <i.Choices><i.Choice @value="b">B</i.Choice></i.Choices>
          </q.Item>
          <q.Actions><q.Next /><q.Submit /></q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    await q.read('activeItem').should.equal('first')
    await q.read('progressText').should.equal('Question 1 of 2')
    await q.choose('a')
    await q.next()
    await q.read('activeItem').should.equal('second')
    await q.read('canSubmit').should.be.true()
    await a11yAudit()
  })

  test('a controlled freeform answer: @value and @onValueChange, and the host has the last word', async function () {
    const submissions = new Submissions()
    const items = [{ name: 'approach', required: true }]
    class State {
      @tracked text = 'Pair with the team'
      changes: string[] = []
      setText = (text: string) => {
        this.changes.push(text)
        this.text = text.toLowerCase()
      }
    }
    const state = new State()
    await render(
      <template>
        <Questionnaire @name="q" @items={{items}} @onSubmit={{submissions.submit}} as |q|>
          <q.Item @name="approach" @required={{true}} as |i|>
            <i.Title>Approach</i.Title>
            <i.Choices>
              <i.Choice @value="incremental">Small steps</i.Choice>
              <i.Input
                aria-label="Another approach"
                @value={{state.text}}
                @onValueChange={{state.setText}}
              />
            </i.Choices>
          </q.Item>
          <q.Actions><q.Submit /></q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    // it shows @value
    await the(q.input()!.value).should.equal('Pair with the team')
    // a value with text is the answer from the first render
    await q.attributeOf(q.input(), 'name').should.equal('approach')
    await q.read('status').should.equal('answered')

    await q.choose('incremental')
    // a fixed answer takes over
    await q.attributeOf(q.input(), 'name').should.be.null()
    // its text stays
    await the(q.input()!.value).should.equal('Pair with the team')

    await q.fillIn('Ship It')
    // @onValueChange hears the typing
    await the(state.changes).should.eql(['Ship It'])
    // it shows what the host passed back
    await the(q.input()!.value).should.equal('ship it')
    // the new value is the answer again
    await q.read('isChecked', 'incremental').should.be.false()
    await q.attributeOf(q.input(), 'name').should.equal('approach')
    await q.submit()
    await the(submissions.last).should.eql({ approach: ['ship it'] })

    state.text = ''
    await settled()
    // the host clearing it clears the answer
    await q.attributeOf(q.input(), 'name').should.be.null()
    await q.read('status').should.equal('unanswered')

    state.text = 'Later'
    await settled()
    await the(q.input()!.value).should.equal('Later')
    // the host filling it makes it the answer
    await q.attributeOf(q.input(), 'name').should.equal('approach')
    await q.read('status').should.equal('answered')
    await a11yAudit()
  })

  test('an active item that no longer applies gives way to the first, and @onItemChange hears it', async function () {
    class State {
      @tracked item = 'unknown'
      @tracked twoApplies = true
      changes: string[] = []
      setItem = (item: string) => {
        this.changes.push(item)
        this.item = item
      }
      get items(): QuestionnaireItemDefinition[] {
        return [{ name: 'one' }, { name: 'two', disabled: !this.twoApplies }]
      }
    }
    const state = new State()
    await render(
      <template>
        <Questionnaire
          @name="q"
          @items={{state.items}}
          @item={{state.item}}
          @onItemChange={{state.setItem}}
          as |q|
        >
          <q.Item @name="one" as |i|>
            <i.Title>One</i.Title>
            <i.Choices><i.Choice @value="a">A</i.Choice></i.Choices>
          </q.Item>
          <q.Item @name="two" @disabled={{if state.twoApplies false true}} as |i|>
            <i.Title>Two</i.Title>
            <i.Choices><i.Choice @value="b">B</i.Choice></i.Choices>
          </q.Item>
          <q.Actions><q.Previous /><q.Skip /><q.Next /><q.Submit /></q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    // an unknown @item: the host is told of the first
    await the(state.changes).should.eql(['one'])
    await the(state.item).should.equal('one')
    await q.read('activeItem').should.equal('one')
    // and it takes focus, as upstream moves to it
    await q.read('isItemFocused', 'one').should.be.true()

    await q.choose('a')
    await q.next()
    await the(state.item).should.equal('two')
    state.twoApplies = false
    await settled()
    // the active item disabled: the first
    await the(state.changes).should.eql(['one', 'two', 'one'])
    await q.read('activeItem').should.equal('one')
    await a11yAudit()
  })

  test('without @items or @defaultItem, it starts on the first rendered item without a word', async function () {
    const changes: string[] = []
    const onItemChange = (item: string) => changes.push(item)
    await render(
      <template>
        <Questionnaire @name="q" @onItemChange={{onItemChange}} as |q|>
          <q.Item @name="first" as |i|>
            <i.Title>First</i.Title>
            <i.Choices><i.Choice @value="a">A</i.Choice></i.Choices>
          </q.Item>
          <q.Item @name="second" as |i|>
            <i.Title>Second</i.Title>
            <i.Choices><i.Choice @value="b">B</i.Choice></i.Choices>
          </q.Item>
          <q.Actions><q.Skip /><q.Next /></q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    await q.read('activeItem').should.equal('first')
    // nothing to tell: it named no item of its own
    await the(changes).should.eql([])
    // and it takes no focus
    await q.read('isFocused').should.be.false()
    await q.skip()
    await the(changes).should.eql(['second'])
    await a11yAudit()
  })

  test('in development, it warns where @items and the rendered items part, once each', async function () {
    const warnings: string[] = []
    const original = console.warn
    console.warn = (...args: unknown[]) => warnings.push(args.map(String).join(' '))
    const items: QuestionnaireItemDefinition[] = [
      { name: 'one', choices: [{ value: 'a' }, { value: 'b' }] },
      { name: 'two', choices: [{ value: 'x' }, { value: 'x' }] },
      { name: 'two' },
      { name: 'ghost' },
    ]
    try {
      await render(
        <template>
          <Questionnaire
            @name="q"
            @items={{items}}
            @defaultItem="missing"
            @shortcuts="letters"
            as |q|
          >
            <q.Item @name="one" @required={{true}} as |i|>
              <i.Title>One</i.Title>
              <i.Choices>
                <i.Choice @value="b">B</i.Choice>
                <i.Choice @value="a">A</i.Choice>
              </i.Choices>
            </q.Item>
            <q.Item @name="two" as |i|>
              <i.Title>Two</i.Title>
              <i.Choices>
                <i.Choice @value="x">X</i.Choice>
                <i.Choice @value="y">Y</i.Choice>
              </i.Choices>
            </q.Item>
            <q.Item @name="extra" as |i|>
              <i.Title>Extra</i.Title>
              <i.Choices><i.Choice @value="z">Z</i.Choice></i.Choices>
            </q.Item>
          </Questionnaire>
        </template>,
      )
      await new StyledQuestionnaireHarness('q').choose('b')
    } finally {
      console.warn = original
    }
    const logged = (text: string) => warnings.filter(warning => warning.includes(text)).length
    for (const text of [
      'Item name "two" is defined more than once.',
      'Choice value "x" is defined more than once in item "two".',
      '@defaultItem "missing" does not identify an enabled item.',
      'Item "one" has different required values in @items and its Item.',
      'Choice order for item "one" differs between @items and the rendered Choices.',
      'Rendered choice "y" in item "two" is missing from @items and will not receive a shortcut.',
      'Item "ghost" is defined in @items but has no rendered Item.',
      'Rendered item "extra" is missing from @items and is excluded from the questionnaire.',
    ]) {
      // each warning shows once
      await the(logged(text)).should.equal(1)
    }
    // each says where it comes from
    await the(warnings.every(warning => warning.includes('[Questionnaire]'))).should.be.true()
    await a11yAudit()
  })

  test('@as on every part, and the navigation buttons as modifiers on your own elements', async function () {
    const items = [{ name: 'one' }, { name: 'two' }]
    await render(
      <template>
        <Questionnaire @name="q" @as="form" @items={{items}} as |q|>
          <q.Item @name="one" @as="section" role="group" aria-labelledby="as-one" as |i|>
            <i.Title @as="h3" id="as-one">One</i.Title>
            <i.Choices @as="section">
              <i.Choice @value="a" @as="label">A</i.Choice>
            </i.Choices>
          </q.Item>
          <q.Item @name="two" as |i|>
            <i.Title>Two</i.Title>
            <i.Choices>
              <i.Choice @value="b">B</i.Choice>
              <i.Input @as="textarea" aria-label="Another answer" />
            </i.Choices>
          </q.Item>
          <q.Actions>
            <q.Previous @as="span" />
            <button type="button" {{q.skip size="sm"}}>Not now</button>
            <button type="button" {{q.next variant="secondary" size="sm"}}>Continue</button>
            <q.Submit />
          </q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new StyledQuestionnaireHarness('q')
    await q.tagNameOf(q.form).should.equal('form')
    await q.tagNameOf(q.item('one')).should.equal('section')
    await q.classesOf(q.item('one')).should.include('jn-questionnaire-item')
    await q.tagNameOf(q.partIn('title', 'one')).should.equal('h3')
    await q.tagNameOf(q.partIn('choices', 'one')).should.equal('section')
    await q.tagNameOf(q.input('two')).should.equal('textarea')
    await q.classesOf(q.input('two')).should.include('jn-questionnaire-input')

    const previous = q.button('previous')
    await q.tagNameOf(previous).should.equal('span')
    await q.classesOf(previous).should.include('jn-button')
    await q.classesOf(previous).should.include('jn-questionnaire-previous')
    // hidden on the first item, as a button would be
    await q.read('canGoBack').should.be.false()

    const next = q.button('next')
    await q.classesOf(next).should.include('jn-button')
    await q.classesOf(next).should.include('jn-button-variant-secondary')
    await q.classesOf(next).should.include('jn-button-size-sm')
    await q.classesOf(next).should.include('jn-questionnaire-next')
    await q.attributeOf(next, 'data-slot').should.equal('questionnaire-next')
    await q.attributeOf(next, 'data-variant').should.equal('secondary')
    await q.attributeOf(next, 'data-size').should.equal('sm')
    await q.attributeOf(next, 'aria-keyshortcuts').should.equal('Enter')
    await q.textOf(next).should.equal('Continue')
    // Skip keeps its default variant
    await q.classesOf(q.button('skip')).should.include('jn-button-variant-outline')
    await q.classesOf(q.button('skip')).should.include('jn-questionnaire-skip')

    await q.choose('a')
    await q.next()
    // the modifier moves on, as Next does
    await q.read('activeItem').should.equal('two')
    // and hides on the last item
    await q.read('isShown', 'next').should.be.false()
    await q.read('canGoBack').should.be.true()
    await q.previous()
    await q.read('activeItem').should.equal('one')
    await q.skip()
    // skipped
    await q.read('activeItem').should.equal('two')
    await q.read('status', 'one').should.equal('skipped')

    await q.fillIn('Something else')
    // the textarea is the answer
    await q.read('status', 'two').should.equal('answered')
    await q.attributeOf(q.input('two'), 'name').should.equal('two')
    await a11yAudit()
  })
})

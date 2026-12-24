import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { focus, render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { modifier } from 'ember-modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Questionnaire, type QuestionnaireItemDefinition } from '@ember-joinery/ember'
import { QuestionnaireHarness } from '@ember-joinery/test-support'

/** What the harness reads when the first render is over, before anything renders again. */
interface FirstRender {
  progress: string
  total: number
  canSkip: boolean
  canGoNext: boolean
  shortcuts: (string | null)[]
}

function firstRenderOf(name: string, into: FirstRender[]) {
  return modifier(() => {
    const q = new QuestionnaireHarness(name)
    into.push({
      progress: q.progressText,
      total: q.total,
      canSkip: q.canSkip,
      canGoNext: q.canGoNext,
      shortcuts: q.choices().map(value => q.shortcut(value)),
    })
  })
}

/** The DOM of a questionnaire, without the ids that each render gives out. */
function markup(name: string): string {
  return new QuestionnaireHarness(name).element.outerHTML
    .replace(
      /\s(id|for|aria-describedby|aria-labelledby|aria-controls|data-test-jn-name)="[^"]*"/g,
      '',
    )
    .replace(/<!---->/g, '')
}

module('Integration | components | questionnaire | items from the template', function (hooks) {
  setupRenderingTest(hooks)

  test('without @items, the first render has the progress, the shortcuts and the actions of a required item', async function (assert) {
    const first: FirstRender[] = []
    const probe = firstRenderOf('q', first)
    await render(
      <template>
        <Questionnaire @name="q" @shortcuts="letters" as |q|>
          <q.Progress />
          <q.Item @name="role" @required={{true}} as |i|>
            <i.Title>Your role?</i.Title>
            <i.Choices>
              <i.Choice @value="design">Design</i.Choice>
              <i.Choice @value="build">Build</i.Choice>
            </i.Choices>
            <i.Error />
          </q.Item>
          <q.Item @name="team" as |i|>
            <i.Title>Your team?</i.Title>
            <i.Choices><i.Choice @value="small">Small</i.Choice></i.Choices>
          </q.Item>
          <q.Item @name="tools" as |i|>
            <i.Title>Your tools?</i.Title>
            <i.Choices><i.Choice @value="ember">Ember</i.Choice></i.Choices>
          </q.Item>
          <q.Item @name="notes" as |i|>
            <i.Title>Anything else?</i.Title>
            <i.Choices><i.Input aria-label="Notes" /></i.Choices>
          </q.Item>
          <q.Actions><q.Previous /><q.Skip /><q.Next /><q.Submit /></q.Actions>
        </Questionnaire>
        <span {{probe}}></span>
      </template>,
    )
    assert.strictEqual(first.length, 1, 'the probe ran once')
    assert.strictEqual(first[0]?.progress, 'Question 1 of 4', 'the progress')
    assert.strictEqual(first[0]?.total, 4)
    assert.false(first[0]?.canSkip, 'no Skip: the item is required')
    assert.true(first[0]?.canGoNext, 'Next shows')
    assert.deepEqual(first[0]?.shortcuts, ['A', 'B'], 'the shortcuts')
    const q = new QuestionnaireHarness('q')
    await q.next()
    assert.strictEqual(q.activeItem, 'role', 'Next waits for the required answer')
    assert.true(q.isInvalid(), 'and shows the error')
    await focus(q.item())
    assert.true(await q.press('b'), 'a letter picks a fixed answer of the active item')
    assert.deepEqual(q.checked(), ['build'])
    await q.next()
    assert.strictEqual(q.progressText, 'Question 2 of 4')
    await a11yAudit()
  })

  test('@items stays the source when the app gives it', async function (assert) {
    const items: QuestionnaireItemDefinition[] = [
      { name: 'one', choices: [{ value: 'a' }] },
      { name: 'two', choices: [{ value: 'b' }] },
    ]
    const warnings: string[] = []
    const original = console.warn
    console.warn = (...args: unknown[]) => warnings.push(args.map(String).join(' '))
    try {
      await render(
        <template>
          <Questionnaire @name="q" @items={{items}} as |q|>
            <q.Progress />
            <q.Item @name="one" as |i|>
              <i.Title>One</i.Title>
              <i.Choices><i.Choice @value="a">A</i.Choice></i.Choices>
            </q.Item>
            <q.Item @name="two" as |i|>
              <i.Title>Two</i.Title>
              <i.Choices><i.Choice @value="b">B</i.Choice></i.Choices>
            </q.Item>
            <q.Item @name="extra" as |i|>
              <i.Title>Extra</i.Title>
              <i.Choices><i.Choice @value="c">C</i.Choice></i.Choices>
            </q.Item>
            <q.Actions><q.Next /></q.Actions>
          </Questionnaire>
        </template>,
      )
    } finally {
      console.warn = original
    }
    const q = new QuestionnaireHarness('q')
    assert.strictEqual(q.progressText, 'Question 1 of 2', 'the items of @items only')
    assert.true(
      warnings.some(warning => warning.includes('Rendered item "extra" is missing from @items')),
      'it warns about the item that @items leaves out',
    )
    await a11yAudit()
  })

  test('an item or a choice that the block adds later takes its place in the template order', async function (assert) {
    class State {
      @tracked middle = false
      @tracked extraChoice = false
    }
    const state = new State()
    await render(
      <template>
        <Questionnaire @name="q" @shortcuts="numbers" as |q|>
          <q.Progress />
          <q.Item @name="first" as |i|>
            <i.Title>First</i.Title>
            <i.Choices>
              {{#if state.extraChoice}}
                <i.Choice @value="zero">Zero</i.Choice>
              {{/if}}
              <i.Choice @value="one">One</i.Choice>
            </i.Choices>
          </q.Item>
          {{#if state.middle}}
            <q.Item @name="middle" as |i|>
              <i.Title>Middle</i.Title>
              <i.Choices><i.Choice @value="m">M</i.Choice></i.Choices>
            </q.Item>
          {{/if}}
          <q.Item @name="last" as |i|>
            <i.Title>Last</i.Title>
            <i.Choices><i.Choice @value="l">L</i.Choice></i.Choices>
          </q.Item>
          <q.Actions><q.Skip /><q.Next /></q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new QuestionnaireHarness('q')
    assert.strictEqual(q.progressText, 'Question 1 of 2')
    assert.strictEqual(q.shortcut('one'), '1')

    state.middle = true
    state.extraChoice = true
    await rerender()
    assert.strictEqual(q.progressText, 'Question 1 of 3')
    assert.deepEqual(
      ['zero', 'one'].map(value => q.shortcut(value)),
      ['1', '2'],
      'the new choice comes first, as in the template',
    )
    await q.skip()
    assert.strictEqual(q.activeItem, 'middle', 'the new item comes between the others')

    state.middle = false
    await rerender()
    assert.strictEqual(q.total, 2)
    await a11yAudit()
  })

  test('a disabled item is passed over, and a disabled choice gets no shortcut', async function (assert) {
    await render(
      <template>
        <Questionnaire @name="q" @shortcuts="letters" as |q|>
          <q.Progress />
          <q.Item @name="off" @disabled={{true}} as |i|>
            <i.Title>Off</i.Title>
            <i.Choices><i.Choice @value="x">X</i.Choice></i.Choices>
          </q.Item>
          <q.Item @name="on" as |i|>
            <i.Title>On</i.Title>
            <i.Choices>
              <i.Choice @value="a" @disabled={{true}}>A</i.Choice>
              <i.Choice @value="b">B</i.Choice>
            </i.Choices>
          </q.Item>
          <q.Actions><q.Next /></q.Actions>
        </Questionnaire>
      </template>,
    )
    const q = new QuestionnaireHarness('q')
    assert.strictEqual(q.activeItem, 'on')
    assert.strictEqual(q.progressText, 'Question 1 of 1')
    assert.strictEqual(q.shortcut('a'), null)
    assert.strictEqual(q.shortcut('b'), 'A')
    await a11yAudit()
  })

  test('the DOM is the same with @items and without it', async function (assert) {
    const items: QuestionnaireItemDefinition[] = [
      { name: 'one', required: true, choices: [{ value: 'a' }, { value: 'b' }] },
      { name: 'two', choices: [{ value: 'c' }] },
    ]
    await render(
      <template>
        <Questionnaire @name="given" @items={{items}} @shortcuts="letters" as |q|>
          <q.Progress />
          <q.Item @name="one" @required={{true}} as |i|>
            <i.Title>One</i.Title>
            <i.Choices>
              <i.Choice @value="a">A</i.Choice>
              <i.Choice @value="b">B</i.Choice>
            </i.Choices>
            <i.Error />
          </q.Item>
          <q.Item @name="two" as |i|>
            <i.Title>Two</i.Title>
            <i.Choices><i.Choice @value="c">C</i.Choice></i.Choices>
          </q.Item>
          <q.Actions><q.Previous /><q.Skip /><q.Next /><q.Submit /></q.Actions>
        </Questionnaire>
        <Questionnaire @name="declared" @shortcuts="letters" as |q|>
          <q.Progress />
          <q.Item @name="one" @required={{true}} as |i|>
            <i.Title>One</i.Title>
            <i.Choices>
              <i.Choice @value="a">A</i.Choice>
              <i.Choice @value="b">B</i.Choice>
            </i.Choices>
            <i.Error />
          </q.Item>
          <q.Item @name="two" as |i|>
            <i.Title>Two</i.Title>
            <i.Choices><i.Choice @value="c">C</i.Choice></i.Choices>
          </q.Item>
          <q.Actions><q.Previous /><q.Skip /><q.Next /><q.Submit /></q.Actions>
        </Questionnaire>
      </template>,
    )
    assert.strictEqual(markup('declared'), markup('given'))
    await a11yAudit()
  })
})

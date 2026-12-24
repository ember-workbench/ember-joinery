import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Form } from '@ember-formwright/ember'
import { FormHarness, field } from '@ember-formwright/test-support'
import { Badge } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import {
  CheckboxGroupFieldHarness,
  ComboboxFieldHarness,
  NativeSelectFieldHarness,
  RadioGroupFieldHarness,
} from '@ember-joinery/formwright/test-support'
import { BadgeHarness, the } from '@ember-joinery/test-support'
import { FieldControl } from 'test-app/tests/helpers/harnesses/formwright/option-blocks'

const plans = [
  { id: 'starter', title: 'Starter', description: 'For everyday use.' },
  { id: 'pro', title: 'Pro', description: 'For advanced use.', popular: true },
]

const tasks = [
  { id: 'push', label: 'Push notifications', description: 'On your phone.' },
  { id: 'email', label: 'Email notifications', description: 'In your inbox.' },
]

const languages = [
  { value: 'en', label: 'English' },
  { value: 'fr', label: 'French' },
  { value: 'de', label: 'German' },
]

class Model {
  @tracked plan: string | null = null
  @tracked given: string | null = null
  @tracked tasks: string[] = []
  @tracked language: string | null = null
  @tracked given_language: string | null = null
}

class OptionsForm extends FormHarness {
  static override formName = 'options'
  @field(RadioGroupFieldHarness) declare plan: RadioGroupFieldHarness
  @field(RadioGroupFieldHarness) declare given: RadioGroupFieldHarness
  @field(CheckboxGroupFieldHarness) declare tasks: CheckboxGroupFieldHarness
  @field(ComboboxFieldHarness) declare language: ComboboxFieldHarness
  @field(NativeSelectFieldHarness) declare given_language: NativeSelectFieldHarness
}

module('Integration | formwright | option blocks', function (hooks) {
  setupRenderingTest(hooks)

  hooks.before(function () {
    setupJoineryForms()
  })

  test('a radio group writes each card from its block: a title, a description and a badge', async function () {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="plan"
            @control="radio"
            @label="Plan"
            @options={{plans}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control @variant="card" as |option plan|>
              <option.Title>{{plan.title}}</option.Title>
              <option.Description>{{plan.description}}</option.Description>
              {{#if plan.popular}}
                <Badge @variant="secondary">Popular</Badge>
              {{/if}}
            </field.Control>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    await the(form.plan.options).should.eql(['starter', 'pro'])
    // the title names the radio
    await the(form.plan.optionLabel('pro')).should.equal('Pro')
    await the(form.plan.optionDescription('pro')).should.equal('For advanced use.')
    const badge = new BadgeHarness()
    await badge.attributeOf('element', 'data-slot').should.equal('badge')
    await badge.textOf().should.equal('Popular')

    await form.plan.select('pro')
    // the field stores the second option
    await the(model.plan).should.equal('pro')
    await the(form.plan.value).should.equal('pro')
    await form.plan.radioGroup.press('ArrowUp')
    // the arrow keys choose, as in a radio group
    await the(model.plan).should.equal('starter')
    await form.plan.radioGroup.press('ArrowDown')
    await the(model.plan).should.equal('pro')
    // A chosen card's description is upstream's muted text on the card's tint (see the radio
    // card test in controls-test): every rule but colour contrast.
    await a11yAudit({ rules: { 'color-contrast': { enabled: false } } })
  })

  test('a block that writes what the accessors show renders the same radio group', async function () {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="plan"
            @control="radio"
            @label="Plan"
            @options={{plans}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control @variant="card" as |option plan|>
              <option.Title>{{plan.title}}</option.Title>
              <option.Description>{{plan.description}}</option.Description>
            </field.Control>
          </f.Field>
          <f.Field
            @for="given"
            @control="radio"
            @label="Plan"
            @options={{plans}}
            @optionLabel="title"
            @storeKey={{true}}
            as |field|
          >
            <field.Control @variant="card" />
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    const given = new FieldControl(form.given).radioGroupMarkup
    await new FieldControl(form.plan).read('radioGroupMarkup').should.equal(given)
    // the harness reads both forms
    await the(form.given.optionLabel('pro')).should.equal('Pro')
    await the(form.given.optionDescription('pro')).should.equal('For advanced use.')
    await a11yAudit({ rules: { 'color-contrast': { enabled: false } } })
  })

  test('a radio list writes each label from its block', async function () {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="plan"
            @control="radio"
            @label="Plan"
            @options={{plans}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control as |option plan|>
              <option.Title>{{plan.title}}</option.Title>
            </field.Control>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    await the(form.plan.optionLabel('starter')).should.equal('Starter')
    await the(form.plan.optionDescription('starter')).should.equal(null)
    const plan = new FieldControl(form.plan)
    // a label alone is font-normal
    await plan.styleOf('radioLabel', 'font-weight').should.equal('400')
    await form.plan.select('starter')
    await the(model.plan).should.equal('starter')
    await a11yAudit()
  })

  test('a checkbox group writes each choice from its block', async function () {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="tasks"
            @control="checkbox-group"
            @label="Tasks"
            @options={{tasks}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control as |option task|>
              <option.Title>{{task.label}}</option.Title>
              <option.Description>{{task.description}}</option.Description>
            </field.Control>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    await the(form.tasks.options).should.eql(['push', 'email'])
    await the(form.tasks.optionLabel('email')).should.equal('Email notifications')
    await the(form.tasks.optionDescription('email')).should.equal('In your inbox.')
    const taskList = new FieldControl(form.tasks)
    // a label with a description is font-medium, as upstream writes it
    await taskList.styleOf('checkboxLabel', 'font-weight').should.equal('500')
    await form.tasks.toggle('email')
    await the(model.tasks).should.eql(['email'])
    await the(form.tasks.value).should.eql(['email'])
    await a11yAudit()
  })

  test('a combobox writes each item from its block; the label still filters and names it', async function () {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="language"
            @control="combobox"
            @label="Language"
            @options={{languages}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control as |language|>
              {{language.label}}
              <span class="text-muted-foreground ms-auto">{{language.value}}</span>
            </field.Control>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    await form.language.typeIn('fr')
    // the label still filters the list
    await the(form.language.items).should.eql(['French'])
    // the block writes each item
    await the(form.language.itemTexts).should.eql(['French fr'])
    await form.language.select('French')
    await the(model.language).should.equal('fr')
    // the input shows the label
    await the(form.language.value).should.equal('French')
    await a11yAudit()
  })

  test('a native select writes the text of each option from its block', async function () {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="given_language"
            @control="native-select"
            @label="Language"
            @placeholder="Choose one"
            @options={{languages}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control as |language|>{{language.label}} ({{language.value}})</field.Control>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    await the(form.given_language.options).should.eql(['en', 'fr', 'de'])
    await the(form.given_language.optionText('de')).should.equal('German (de)')
    await form.given_language.select('de')
    await the(form.given_language.value).should.equal('de')
    // the chosen option, as it shows
    await the(form.given_language.text).should.equal('German (de)')
    await a11yAudit()
  })
})

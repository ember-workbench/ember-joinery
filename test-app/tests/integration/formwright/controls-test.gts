import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { fillIn, render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { array } from '@ember/helper'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Form, type ErrorMap } from '@ember-formwright/ember'
import { CurrencyHarness, FormHarness, field } from '@ember-formwright/test-support'
import { FieldGroup, InputGroup, Rating, Slider } from '@ember-joinery/ember'
import { RatingHarness, SliderHarness, the } from '@ember-joinery/test-support'
import { JoineryFieldLayout, setupJoineryForms } from '@ember-joinery/formwright'
import {
  CheckboxFieldHarness,
  CheckboxGroupFieldHarness,
  ComboboxFieldHarness,
  DatePickerFieldHarness,
  InputFieldHarness,
  InputOTPFieldHarness,
  NativeSelectFieldHarness,
  NumberFieldHarness,
  RadioGroupFieldHarness,
  RatingFieldHarness,
  SelectFieldHarness,
  SliderFieldHarness,
  SwitchFieldHarness,
  ToggleFieldHarness,
  ToggleGroupFieldHarness,
} from '@ember-joinery/formwright/test-support'
import { ControlsPageHarness } from 'test-app/tests/helpers/harnesses/formwright/controls'

const languages = [
  { value: 'en', label: 'English' },
  { value: 'fr', label: 'French' },
  { value: 'de', label: 'German' },
]

const plans = [
  { id: 'starter', title: 'Starter', description: 'For everyday use.' },
  { id: 'pro', title: 'Pro', description: 'For advanced use.' },
]

const tasks = [
  { id: 'push', label: 'Push notifications' },
  { id: 'email', label: 'Email notifications' },
  { id: 'sms', label: 'Text messages', disabled: true },
]

const sizes = ['s', 'm', 'l']

class Settings {
  @tracked language: string | null = null
  @tracked nativeLanguage: unknown = null
  @tracked plan: string | null = null
  @tracked tasks: string[] = []
  @tracked size: string | null = null
  @tracked marks: string[] = []
  @tracked bold = false
  @tracked volume = 50
  @tracked price: number[] = [20, 80]
  @tracked stars: number | null = null
  @tracked code = ''
  @tracked framework: string | null = null
  @tracked dob: Date | null = null
  @tracked seats: number | null = 2
  @tracked budget: number | null = 1200
  @tracked bio = ''
  @tracked about = ''
  @tracked agree = false
  @tracked notify = false
}

class Mode {
  @tracked readonly = false
  @tracked disabled = false
}

class Group {
  @tracked wide = false
}

class SettingsForm extends FormHarness {
  static override formName = 'settings'
  @field(SelectFieldHarness) declare language: SelectFieldHarness
  @field(NativeSelectFieldHarness) declare nativeLanguage: NativeSelectFieldHarness
  @field(RadioGroupFieldHarness) declare plan: RadioGroupFieldHarness
  @field(CheckboxGroupFieldHarness) declare tasks: CheckboxGroupFieldHarness
  @field(ToggleGroupFieldHarness) declare size: ToggleGroupFieldHarness
  @field(ToggleGroupFieldHarness) declare marks: ToggleGroupFieldHarness
  @field(ToggleFieldHarness) declare bold: ToggleFieldHarness
  @field(SliderFieldHarness) declare volume: SliderFieldHarness
  @field(SliderFieldHarness) declare price: SliderFieldHarness
  @field(RatingFieldHarness) declare stars: RatingFieldHarness
  @field(InputOTPFieldHarness) declare code: InputOTPFieldHarness
  @field(ComboboxFieldHarness) declare framework: ComboboxFieldHarness
  @field(DatePickerFieldHarness) declare dob: DatePickerFieldHarness
  @field(NumberFieldHarness) declare seats: NumberFieldHarness
  @field(CurrencyHarness) declare budget: CurrencyHarness
  @field(InputFieldHarness) declare bio: InputFieldHarness
  @field(InputFieldHarness) declare about: InputFieldHarness
  @field(CheckboxFieldHarness) declare agree: CheckboxFieldHarness
  @field(SwitchFieldHarness) declare notify: SwitchFieldHarness
}

const requireLanguage = (model: Settings): ErrorMap =>
  model.language ? {} : { language: ['Choose a language.'] }

const requireTasks = (model: Settings): ErrorMap =>
  model.tasks.length ? {} : { tasks: ['Choose at least one.'] }

module('Integration | formwright | controls', function (hooks) {
  setupRenderingTest(hooks)

  // A harness made when the test starts, so that `should` can wrap its readers.
  let page: ControlsPageHarness
  hooks.beforeEach(function () {
    page = new ControlsPageHarness()
  })

  hooks.before(function () {
    setupJoineryForms()
  })

  test("select is Joinery's Select, its trigger the field wide and named by the label", async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" @validator={{requireLanguage}} as |f|>
          <FieldGroup>
            <f.Field
              @for="language"
              @control="select"
              @label="Spoken language"
              @placeholder="Select"
              @options={{languages}}
              @storeKey={{true}}
            />
          </FieldGroup>
          <f.Submit>Save</f.Submit>
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    const trigger = form.language.control
    await page.attributeOf(trigger, 'role').should.equal('combobox')
    await page.classesOf(trigger).should.include('jn-select-trigger')
    await the(form.language.text).should.equal('Select')
    await the(form.language.value).should.equal(null)
    // a vertical field stretches the trigger, as upstream does
    await the(trigger.getBoundingClientRect().width).should.equal(
      page.slot('field', form.language.element)!.getBoundingClientRect().width,
    )

    await form.submit()
    await the(form.language.errors).should.eql(['Choose a language.'])
    await page.attributeOf(trigger, 'aria-invalid').should.equal('true')

    await form.language.open()
    await the(form.language.options).should.eql(['en', 'fr', 'de'])
    await form.language.select('fr')
    // it stores the key
    await the(model.language).should.equal('fr')
    await the(form.language.value).should.equal('fr')
    await the(form.language.text).should.equal('French')
    await the(form.language.isInvalid).should.be.false()
    await a11yAudit()
  })

  test('a select writes its own items with a block', async function () {
    const model = new Settings()
    model.language = 'auto'
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field
            @for="language"
            @control="select"
            @label="Spoken language"
            @options={{languages}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control @position="popper" as |s|>
              <s.Item @value="auto">Auto</s.Item>
              <s.Separator />
              {{#each languages as |language|}}
                <s.Item @value={{language.value}}>{{language.label}}</s.Item>
              {{/each}}
            </field.Control>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    // a key from the block shows its item
    await the(form.language.text).should.equal('Auto')
    await form.language.select('de')
    await the(model.language).should.equal('de')
    await form.language.select('auto')
    // an item with no option behind it stores its key
    await the(model.language).should.equal('auto')
    await a11yAudit()
  })

  test("native-select is Joinery's Native Select, with Formwright's harness", async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field
            @for="nativeLanguage"
            @control="native-select"
            @label="Language"
            @placeholder="Choose one"
            @options={{languages}}
            @optionKey="value"
          />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await page.classesOf(form.nativeLanguage.control).should.include('jn-native-select')
    await the(form.nativeLanguage.options).should.eql(['en', 'fr', 'de'])
    await form.nativeLanguage.select('de')
    // it stores the option
    await the(model.nativeLanguage).should.eql(languages[2])
    await the(form.nativeLanguage.value).should.equal('de')
    await a11yAudit()
  })

  test('radio is a Radio Group in a FieldSet; the arrow keys move between choices', async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field
            @for="plan"
            @control="radio"
            @label="Plan"
            @hint="Upgrade any time."
            @options={{plans}}
            @optionLabel="title"
            @storeKey={{true}}
          />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    const set = page.fieldsetOf(form.plan.element)!
    await page.attributeOf(set, 'data-slot').should.equal('field-set')
    await page.attributeOf(set.firstElementChild, 'data-slot').should.equal('field-legend')
    await page.attributeOf(set.firstElementChild, 'data-variant').should.equal('legend')
    await page.textOf(set.firstElementChild).should.equal('Plan')
    await page.locate(page.radioGroup).should.not.be.absent()
    // a set of radios sits closer, gap-3
    await the(getComputedStyle(set).rowGap).should.equal('12px')
    await the(form.plan.options).should.eql(['starter', 'pro'])
    await the(page.slots('field-description', set)).should.have.length(3)

    await form.plan.select('pro')
    await the(model.plan).should.equal('pro')
    await the(form.plan.value).should.equal('pro')
    await form.plan.radioGroup.press('ArrowUp')
    // the arrow keys choose too
    await the(model.plan).should.equal('starter')
    await a11yAudit()
  })

  test('a radio group shows its choices as cards with @variant="card"', async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field
            @for="plan"
            @control="radio"
            @label="Plan"
            @options={{plans}}
            @optionLabel="title"
            @storeKey={{true}}
            @layout={{component JoineryFieldLayout legend="label"}}
            as |field|
          >
            <field.Control @variant="card" />
          </f.Field>
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await page.attributeOf(page.legendOf(), 'data-variant').should.equal('label')
    await the(page.cardFields).should.have.length(2)
    await page.locate(page.slot('field-title')).should.be.absent()
    const pro = page.optionOf('pro', form.element)!
    await page.attributeOf(pro, 'aria-labelledby').should.not.be.null()
    await form.plan.select('pro')
    await the(model.plan).should.equal('pro')
    const card = page.cardOf(pro)!
    // a choice card has a border
    await the(getComputedStyle(card).borderTopWidth).should.not.equal('0px')
    // A chosen card's description is upstream's muted text on the card's tint, under AA's
    // 4.5:1 (see the Forms page's Accessibility notes): every rule but colour contrast, then
    // colour contrast on all but it.
    await a11yAudit({ rules: { 'color-contrast': { enabled: false } } })
    await a11yAudit(
      {
        include: [['#ember-testing-container']],
        exclude: [
          ['[data-slot="field-label"]:has([aria-checked="true"]) [data-slot="field-description"]'],
        ],
      },
      { runOnly: ['color-contrast'] },
    )
  })

  test('checkbox-group is Checkboxes in a FieldGroup, and @max caps them', async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" @validator={{requireTasks}} as |f|>
          <f.Field
            @for="tasks"
            @control="checkbox-group"
            @label="Tasks"
            @options={{tasks}}
            @storeKey={{true}}
            @max={{1}}
          />
          <f.Submit>Save</f.Submit>
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await page.classesOf(page.slot('checkbox-group')).should.include('jn-field-group')
    const set = page.fieldsetOf(form.tasks.element)!
    await the(getComputedStyle(set).rowGap).should.equal('12px')
    const label = page.checkboxGroupLabelOf(form.element)!
    // a choice's label is font-normal
    await the(getComputedStyle(label).fontWeight).should.equal('400')

    await form.submit()
    await the(form.tasks.errors).should.eql(['Choose at least one.'])
    await the(page.invalidChoiceFields).should.have.length(3)

    await form.tasks.toggle('email')
    await the(model.tasks).should.eql(['email'])
    await the(form.tasks.value).should.eql(['email'])
    // @max is reached
    await the(await form.tasks.isOptionDisabled('push')).should.be.true()
    // a disabled option
    await the(await form.tasks.isOptionDisabled('sms')).should.be.true()
    await form.tasks.select([])
    await the(model.tasks).should.eql([])
    await the(await form.tasks.isOptionDisabled('push')).should.be.false()
    await a11yAudit()
  })

  test('toggle-group is a Toggle Group, single or multiple by the value', async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="size" @control="toggle-group" @label="Size" @options={{sizes}} as |field|>
            <field.Control @variant="outline" as |option|>{{option}}</field.Control>
          </f.Field>
          <f.Field @for="marks" @control="toggle-group" @label="Marks" @options={{sizes}} />
          <f.Field @for="bold" @control="toggle" @label="Bold" />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await page.textOf(page.legendOf(form.size.element)).should.equal('Size')
    // with a block, each item is named by its option's label
    await page.attributeOf(page.optionOf('m', form.size.element), 'aria-label').should.equal('m')
    await page.attributeOf(page.optionOf('m', form.marks.element), 'aria-label').should.be.null()
    await form.size.toggle('m')
    await the(model.size).should.equal('m')
    await the(form.size.value).should.eql(['m'])
    await form.size.toggle('l')
    // a single group keeps one
    await the(model.size).should.equal('l')

    await form.marks.select(['s', 'l'])
    await the(model.marks).should.eql(['s', 'l'])
    await the(form.marks.value).should.eql(['s', 'l'])

    await the(form.bold.value).should.be.false()
    await form.bold.toggle()
    await the(model.bold).should.be.true()
    // a toggle shows its label without a block
    await page.textOf(form.bold.control).should.equal('Bold')
    await a11yAudit()
  })

  test('slider is a Slider, a number or a range', async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="volume" @control="slider" @label="Volume" @step={{10}} />
          <f.Field @for="price" @control="range" @label="Price" @min={{0}} @max={{100}} />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await the(form.volume.value).should.eql([50])
    await form.volume.press('ArrowRight')
    // it stores a number, in steps of @step
    await the(model.volume).should.equal(60)
    await the(form.price.value).should.eql([20, 80])
    await form.price.press('ArrowLeft', 1)
    // a range stores a list
    await the(model.price).should.eql([20, 79])
    await the(form.price.slider.labels).should.eql(['Price, Minimum', 'Price, Maximum'])
    await the(form.volume.slider.labels).should.eql(['Volume'])
    await a11yAudit()
  })

  test("a slider's hint and errors describe each thumb, aria-invalid while the field is", async function () {
    const model = new Settings()
    const requireLoud = (settings: Settings): ErrorMap =>
      settings.volume >= 60 ? {} : { volume: ['Turn it up to at least 60.'] }
    await render(
      <template>
        <Form @model={{model}} @name="settings" @validator={{requireLoud}} as |f|>
          <FieldGroup>
            <f.Field @for="bio" @label="Bio" />
            <f.Field
              @for="volume"
              @control="slider"
              @label="Volume"
              @hint="Turn it up in steps of ten."
              @step={{10}}
            />
            <f.Field @for="price" @control="range" @label="Price" @hint="Between $0 and $100." />
          </FieldGroup>
          <f.Submit>Save</f.Submit>
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    const hintOf = (field: SliderFieldHarness): string => page.hintOf(field.element)!.id
    const errorsOf = (field: SliderFieldHarness): string => page.errorsOf(field.element)!.id
    const volumeThumb = form.volume.slider.thumbs[0]!
    // the field's id is on its first thumb
    await the(form.volume.control).should.equal(volumeThumb)
    await page.attributeOf(form.volume.control, 'role').should.equal('slider')
    for (const thumb of [...form.volume.slider.thumbs, ...form.price.slider.thumbs]) {
      const field = form.volume.element.contains(thumb) ? form.volume : form.price
      // its hint describes it
      await page.attributeOf(thumb, 'aria-describedby').should.equal(hintOf(field))
      await page.attributeOf(thumb, 'aria-invalid').should.be.null()
    }

    await form.submit()
    await the(form.volume.isInvalid).should.be.true()
    await the(form.volume.errors).should.eql(['Turn it up to at least 60.'])
    await page
      .attributeOf(volumeThumb, 'aria-describedby')
      .should.equal(`${hintOf(form.volume)} ${errorsOf(form.volume)}`)
    await page.attributeOf(volumeThumb, 'aria-invalid').should.equal('true')
    // a failed submit focuses the invalid slider
    await page.isFocusedAt(volumeThumb).should.be.true()
    for (const thumb of form.price.slider.thumbs) {
      // a valid range is not invalid
      await page.attributeOf(thumb, 'aria-invalid').should.be.null()
    }
    await a11yAudit()

    await form.volume.press('ArrowRight')
    await the(model.volume).should.equal(60)
    // its error clears as it is fixed
    await the(form.volume.isInvalid).should.be.false()
    await page.attributeOf(volumeThumb, 'aria-describedby').should.equal(hintOf(form.volume))
    await page.attributeOf(volumeThumb, 'aria-invalid').should.be.null()
    await a11yAudit()
  })

  test("a slider field renders Joinery's Slider markup", async function () {
    const model = new Settings()
    await render(
      <template>
        <Slider @defaultValue={{array 20 80}} @name="plain" />
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="price" @control="range" @label="Price" />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    const markup = (root: HTMLElement): string[] =>
      [root, ...page.slotted(root)].map(
        element => `${element.dataset['slot']}: ${rendering(element).classes.join(' ')}`,
      )
    const plain = new SliderHarness('plain')
    await the(markup(form.price.slider.element)).should.eql(markup(plain.element))
    await the(markup(plain.element)).should.eql([
      'slider: jn-slider',
      'slider-track: jn-slider-track',
      'slider-range: jn-slider-range',
      'slider-thumb: jn-slider-thumb',
      'slider-thumb: jn-slider-thumb',
    ])
    await a11yAudit()
  })

  test('rating is a Rating, named by the label: a star picks it, and the same star clears it', async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="stars" @control="rating" @label="Stars" @hint="How was it?" />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    const { rating } = form.stars
    // the field's id is on the Rating
    await the(form.stars.control).should.equal(rating.element)
    await rating.attributeOf('element', 'role').should.equal('radiogroup')
    // the field's label names its group
    await the(rating.label).should.equal('Stars')
    // which is the only group: the field is a Field, not a FieldSet around it
    await page.locate(page.slot('field-set', form.stars.element)).should.be.absent()
    await the(form.stars.options).should.eql([1, 2, 3, 4, 5])
    // no rating to start with
    await the(form.stars.value).should.equal(null)
    await the(rating.labelOf(3)).should.equal('3 stars')

    await form.stars.select(4)
    // it stores the rating picked
    await the(model.stars).should.equal(4)
    await the(form.stars.stars).should.equal('★ ★ ★ ★ ☆')
    await the((rating.input(4) as HTMLInputElement).checked).should.be.true()

    await form.stars.focus()
    await form.stars.press('ArrowRight')
    // the arrow keys move between the stars, and pick them
    await the(model.stars).should.equal(5)
    await the(rating.focused).should.equal(5)

    await form.stars.select(5)
    // picking the rating already picked clears it
    await the(model.stars).should.equal(null)
    await the(form.stars.stars).should.equal('☆ ☆ ☆ ☆ ☆')
    await a11yAudit()
  })

  test('a rating takes half stars with @step, and as many as @max', async function () {
    const model = new Settings()
    model.stars = 2.5
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="stars" @control="rating" @label="Stars" @max={{3}} @step={{0.5}} />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await the(form.stars.options).should.eql([0.5, 1, 1.5, 2, 2.5, 3])
    await the(form.stars.value).should.equal(2.5)
    await page.attributeOf(form.stars.rating.item(2.5), 'data-half').should.equal('start')
    await page.attributeOf(form.stars.rating.item(3), 'data-half').should.equal('end')
    await form.stars.select(1.5)
    await the(model.stars).should.equal(1.5)
    await a11yAudit()
  })

  test("a rating's hint and errors describe each radio, aria-invalid while the field is", async function () {
    const model = new Settings()
    const requireStars = (settings: Settings): ErrorMap =>
      settings.stars ? {} : { stars: ['Rate it, please.'] }
    await render(
      <template>
        <Form @model={{model}} @name="settings" @validator={{requireStars}} as |f|>
          <FieldGroup>
            <f.Field @for="bio" @label="Bio" />
            <f.Field @for="stars" @control="rating" @label="Stars" @hint="How was it?" />
          </FieldGroup>
          <f.Submit>Save</f.Submit>
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    const hint = page.hintOf(form.stars.element)!.id
    const errors = (): string => page.errorsOf(form.stars.element)!.id
    const radios = form.stars.rating.options.map(value => form.stars.rating.input(value))
    for (const radio of radios) {
      // its hint describes each radio
      await page.attributeOf(radio, 'aria-describedby').should.equal(hint)
      await page.attributeOf(radio, 'aria-invalid').should.be.null()
    }

    await form.submit()
    await the(form.stars.isInvalid).should.be.true()
    await the(form.stars.errors).should.eql(['Rate it, please.'])
    for (const radio of radios) {
      await page.attributeOf(radio, 'aria-describedby').should.equal(`${hint} ${errors()}`)
      await page.attributeOf(radio, 'aria-invalid').should.equal('true')
    }
    // a failed submit focuses the first star
    await page.isFocusedAt(radios[0]).should.be.true()
    await a11yAudit()

    await form.stars.select(3)
    // its error clears as it is fixed
    await the(form.stars.isInvalid).should.be.false()
    for (const radio of radios) {
      await page.attributeOf(radio, 'aria-describedby').should.equal(hint)
      await page.attributeOf(radio, 'aria-invalid').should.be.null()
    }
    await a11yAudit()
  })

  test("a rating field renders Joinery's Rating markup", async function () {
    const model = new Settings()
    model.stars = 2
    await render(
      <template>
        <Rating @defaultValue={{2}} @name="plain" aria-label="Plain" />
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="stars" @control="rating" @label="Stars" />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    const plain = new RatingHarness('plain')
    const markup = (root: HTMLElement): string[] =>
      [root, ...page.slotted(root)].map(
        element => `${element.dataset['slot']}: ${rendering(element).classes.join(' ')}`,
      )
    await the(markup(form.stars.rating.element)).should.eql(markup(plain.element))
    await the(markup(plain.element).slice(0, 3)).should.eql([
      'rating: jn-rating',
      'rating-items: jn-rating-items',
      'rating-item: jn-rating-item',
    ])
    // Each item's own attributes, and its radio's, but for what the field adds to the radio.
    const FIELD_ONLY = new Set([
      'id',
      'name',
      'aria-describedby',
      'aria-invalid',
      'data-test-fw-option',
    ])
    const attributesOf = (element: Element): string =>
      [...element.attributes]
        .filter(a => !FIELD_ONLY.has(a.name))
        .map(a => `${a.name}=${a.value}`)
        .sort()
        .join(' ')
    const shape = (harness: RatingHarness): string[] =>
      harness.items.flatMap(item => [
        attributesOf(item),
        attributesOf(page.inputOf(item)!),
        page
          .labelOf(item)!
          // Before Ember 7.1 `As` renders through a classic component, whose id is Ember's own.
          .innerHTML.replace(/ id="ember\d+"/g, '')
          .replace(/<!---->/g, '')
          .replace(/\s+/g, ' ')
          .replace(/> | </g, m => m.trim()),
      ])
    await the(shape(form.stars.rating)).should.eql(shape(plain))
    await page.attributeOf(form.stars.rating.element, 'data-size').should.equal('default')
    await a11yAudit()
  })

  test("in a vertical field each control is the field wide, through its own root's box", async function () {
    const model = new Settings()
    const group = new Group()
    await render(
      <template>
        <div style={{if group.wide "width: 40rem" "width: 20rem"}}>
          <Form
            @model={{model}}
            @name="settings"
            @layout={{if group.wide "joinery-responsive" "joinery-vertical"}}
            as |f|
          >
            <FieldGroup>
              <f.Field @for="bio" @label="Bio" />
              <f.Field
                @for="language"
                @control="select"
                @label="Language"
                @options={{languages}}
                @storeKey={{true}}
              />
              <f.Field
                @for="framework"
                @control="combobox"
                @label="Framework"
                @options={{languages}}
                @storeKey={{true}}
              />
              <f.Field @for="dob" @control="date-picker" @label="Date of birth" />
            </FieldGroup>
          </Form>
        </div>
      </template>,
    )
    const form = new SettingsForm()
    const width = (element: Element): number => element.getBoundingClientRect().width
    const fieldWidth = (): number => width(page.slot('field', form.bio.element)!)
    const controls = (): [string, Element][] => [
      ['select', form.language.selectHarness.trigger],
      ['combobox', page.comboboxInputOf(form.framework.element)!],
      ['date picker', form.dob.control],
    ]
    // an input is the field wide
    await the(width(form.bio.control)).should.equal(fieldWidth())
    for (const [, control] of controls()) {
      // and so is this control
      await the(width(control)).should.equal(fieldWidth())
    }

    group.wide = true
    await settled()
    for (const [, control] of controls()) {
      // responsive, in a group 28rem wide, this control sizes to its content
      await the(width(control) < fieldWidth() / 2).should.be.true()
    }
    await a11yAudit()
  })

  test('input-otp is an Input OTP, in groups', async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="code" @control="input-otp" @label="Code" @maxLength={{6}} as |field|>
            <field.Control @groups={{array 3 3}} />
          </f.Field>
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await the(form.code.otp.slots.length).should.equal(6)
    await the(form.code.otp.groups.length).should.equal(2)
    await the(form.code.otp.separators.length).should.equal(1)
    await form.code.fillIn('123456')
    await the(model.code).should.equal('123456')
    await the(form.code.isComplete).should.be.true()
    // its label names it
    await the(form.code.otp.label).should.equal('Code')
    await a11yAudit()
  })

  test('combobox is a Combobox that filters the options', async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field
            @for="framework"
            @control="combobox"
            @label="Language"
            @placeholder="Select a language"
            @options={{languages}}
            @storeKey={{true}}
          />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await form.framework.typeIn('fr')
    await the(form.framework.items).should.eql(['French'])
    await form.framework.select('French')
    await the(model.framework).should.equal('fr')
    await the(form.framework.value).should.equal('French')
    await a11yAudit()
  })

  test("date-picker is upstream's Date Picker: a Popover's Calendar", async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="dob" @control="date-picker" @label="Date of birth" @locale="en-US" />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await the(form.dob.isEmpty).should.be.true()
    await the(form.dob.text).should.equal('Pick a date')
    await form.dob.pick('2026-11-10')
    await the(model.dob?.toDateString()).should.equal(new Date(2026, 10, 10).toDateString())
    await the(form.dob.text).should.equal('November 10, 2026')
    // picking a day closes it
    await the(form.dob.datePicker.isOpen).should.be.false()
    await the(form.dob.isEmpty).should.be.false()
    await a11yAudit()
  })

  test("number, currency and textarea are Joinery's Input and Textarea", async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="seats" @control="number" @label="Seats" @min={{1}} as |field|>
            <field.Control @autocomplete="off" />
          </f.Field>
          <f.Field
            @for="budget"
            @control="currency"
            @label="Budget"
            @currency="EUR"
            @locale="en-US"
          />
          <f.Field @for="bio" @control="textarea" @label="Bio" as |field|>
            <InputGroup as |g|>
              <field.Control @group={{g}} @rows={{4}} />
              <g.Addon @align="block-end"><g.Text>{{field.value.length}}/100</g.Text></g.Addon>
            </InputGroup>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await page.classesOf(form.seats.control).should.include('jn-input')
    await page.attributeOf(form.seats.control, 'type').should.equal('number')
    await page.attributeOf(form.seats.control, 'autocomplete').should.equal('off')
    await form.seats.fillIn(4)
    await the(model.seats).should.equal(4)
    await form.seats.fillIn('')
    await the(model.seats).should.equal(null)

    await page.classesOf(form.budget.control).should.include('jn-input')
    await page.classesOf(form.budget.control).should.include('fw-currency')
    await the(form.budget.value).should.equal('€1,200.00')
    await form.budget.fillIn('99.5')
    await the(model.budget).should.equal(99.5)

    await page.classesOf(form.bio.control).should.include('jn-input-group-textarea')
    await page.attributeOf(form.bio.control, 'data-slot').should.equal('input-group-control')
    await page.attributeOf(form.bio.control, 'rows').should.equal('4')
    await form.bio.fillIn('Hello')
    await the(model.bio).should.equal('Hello')
    await page.textOf(page.slot('input-group')).should.equal('5/100')
    await a11yAudit()
  })

  test('a number field keeps the zeros of a decimal that is half typed', async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="seats" @control="number" @label="Seats" @step="any" />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    const input = form.seats.control as HTMLInputElement
    for (const typed of ['1', '1.0', '1.05']) {
      await fillIn(input, typed)
      await the(input.value).should.equal(typed)
      await the(model.seats).should.equal(Number(typed))
    }
    model.seats = 7
    await settled()
    await the(input.value).should.equal('7')
    await fillIn(input, '')
    await the(model.seats === null).should.be.true()
    await the(input.value).should.equal('')
  })

  test('a date-picker field shows an invalid date as no date', async function () {
    const model = new Settings()
    model.dob = new Date(Number.NaN)
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="dob" @control="date-picker" @label="Date of birth" />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await the(form.dob.isEmpty).should.be.true()
    await the(form.dob.text).should.equal('Pick a date')
  })

  test("Glint checks a field against the args of Joinery's control of its name", async function () {
    // Formwright's own textarea takes no @rows, @autocomplete or @group. Joinery declares its
    // names, so Glint checks each field against Joinery's control.
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field @for="about" @control="textarea" @label="About" @maxLength={{200}} as |field|>
            <field.Control @rows={{6}} @autocomplete="off" />
          </f.Field>
          <f.Field @for="bio" @control="textarea" @label="Bio" as |field|>
            <InputGroup as |g|>
              <field.Control @group={{g}} @rows={{3}} />
            </InputGroup>
          </f.Field>
          <f.Field @for="seats" @control="number" @label="Seats" as |field|>
            {{! @glint-expect-error: Joinery's Input has no @rows }}
            <field.Control @rows={{6}} />
          </f.Field>
          {{! @glint-expect-error: "code" holds a string, and a number field stores a number }}
          <f.Field @for="code" @control="number" @label="Code" />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    await page.tagNameOf(form.about.control).should.equal('textarea')
    await page.attributeOf(form.about.control, 'rows').should.equal('6')
    await page.attributeOf(form.about.control, 'autocomplete').should.equal('off')
    await page.attributeOf(form.about.control, 'maxlength').should.equal('200')
    await page.attributeOf(form.bio.control, 'rows').should.equal('3')
    await page.classesOf(form.bio.control).should.include('jn-input-group-textarea')
    await a11yAudit()
  })

  test("a textarea field's @showCount puts its count in an Input Group, as Formwright's shows one", async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" as |f|>
          <f.Field
            @for="bio"
            @control="textarea"
            @label="Bio"
            @showCount={{true}}
            @maxLength={{100}}
          />
          <f.Field @for="about" @control="textarea" @label="About" @showCount={{true}} />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    const group = page.slot('input-group', form.bio.element)!
    await page.classesOf(form.bio.control).should.include('jn-input-group-textarea')
    await page.attributeOf(form.bio.control, 'data-slot').should.equal('input-group-control')
    // the textarea is in the group
    await the(group.contains(form.bio.control)).should.be.true()
    const count = page.characterCountOf(group)!
    await page.textOf(count).should.equal('0 / 100')
    await page.attributeOf(count, 'aria-live').should.equal('polite')
    await form.bio.fillIn('Hello')
    await the(model.bio).should.equal('Hello')
    // it counts as you type
    await page.textOf(count).should.equal('5 / 100')
    await form.about.fillIn('Hi')
    // with no @maxLength, the length
    await page.textOf(page.characterCountOf(form.about.element)).should.equal('2')
    await a11yAudit()
  })

  test("in an inline form's callout, a select, a combobox and a date picker open and pick in it", async function () {
    const model = new Settings()
    await render(
      <template>
        <Form @model={{model}} @name="settings" @inline={{true}} @callout={{true}} as |f|>
          <f.Field
            @for="language"
            @control="select"
            @label="Language"
            @options={{languages}}
            @storeKey={{true}}
          />
          <f.Field
            @for="framework"
            @control="combobox"
            @label="Framework"
            @options={{languages}}
            @storeKey={{true}}
          />
          <f.Field @for="dob" @control="date-picker" @label="Date of birth" @locale="en-US" />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    const isOpen = (harness: { element: Element }): boolean => page.isCalloutOpen(harness.element)

    await form.language.edit()
    // the select's callout opens
    await the(isOpen(form.language)).should.be.true()
    await form.language.select('fr')
    // and stays open while its list picks, over it
    await the(isOpen(form.language)).should.be.true()
    await form.language.commit()
    await the(model.language).should.equal('fr')

    await form.framework.edit()
    await form.framework.select('German')
    // a combobox's list picks in its callout too
    await the(isOpen(form.framework)).should.be.true()
    await form.framework.commit()
    await the(model.framework).should.equal('de')

    await form.dob.edit()
    await form.dob.pick('2026-11-10')
    // and a date picker's calendar
    await the(isOpen(form.dob)).should.be.true()
    await form.dob.commit()
    await the(model.dob?.toDateString()).should.equal(new Date(2026, 10, 10).toDateString())
    await a11yAudit()
  })

  test('readonly and disabled reach every control, each as it can take them', async function () {
    const model = new Settings()
    const mode = new Mode()
    await render(
      <template>
        <Form
          @model={{model}}
          @name="settings"
          @readonly={{mode.readonly}}
          @disabled={{mode.disabled}}
          as |f|
        >
          <f.Field @for="bio" @label="Bio" />
          <f.Field @for="about" @control="textarea" @label="About" />
          <f.Field @for="seats" @control="number" @label="Seats" />
          <f.Field @for="budget" @control="currency" @label="Budget" @locale="en-US" />
          <f.Field
            @for="language"
            @control="select"
            @label="Language"
            @options={{languages}}
            @storeKey={{true}}
          />
          <f.Field
            @for="nativeLanguage"
            @control="native-select"
            @label="Native language"
            @options={{languages}}
          />
          <f.Field
            @for="framework"
            @control="combobox"
            @label="Framework"
            @options={{languages}}
            @storeKey={{true}}
          />
          <f.Field @for="agree" @control="checkbox" @label="Agree" />
          <f.Field @for="notify" @control="switch" @label="Notify" />
          <f.Field @for="bold" @control="toggle" @label="Bold" />
          <f.Field
            @for="plan"
            @control="radio"
            @label="Plan"
            @options={{plans}}
            @storeKey={{true}}
          />
          <f.Field
            @for="tasks"
            @control="checkbox-group"
            @label="Tasks"
            @options={{tasks}}
            @storeKey={{true}}
          />
          <f.Field
            @for="size"
            @control="toggle-group"
            @label="Size"
            @options={{sizes}}
            @storeKey={{true}}
          />
          <f.Field @for="volume" @control="slider" @label="Volume" />
          <f.Field @for="stars" @control="rating" @label="Stars" />
          <f.Field @for="code" @control="input-otp" @label="Code" />
          <f.Field @for="dob" @control="date-picker" @label="Date of birth" />
        </Form>
      </template>,
    )
    const form = new SettingsForm()
    const textual = [form.bio, form.about, form.seats, form.budget] as const
    const pressable = [
      form.language,
      form.nativeLanguage,
      form.agree,
      form.notify,
      form.bold,
      form.code,
      form.dob,
    ] as const
    const options = (harness: { element: Element }) => [...page.optionsOf(harness.element)]

    mode.readonly = true
    await settled()
    for (const harness of textual) {
      // the field is read-only
      await page.attributeOf(harness.control, 'readonly').should.equal('')
      // the field still takes focus
      await the((harness.control as HTMLButtonElement).disabled).should.be.false()
    }
    // a combobox's input is read-only
    await page.attributeOf(form.framework.control, 'readonly').should.equal('')
    await page.attributeOf(form.framework.control, 'aria-readonly').should.equal('true')
    await the((form.framework.control as HTMLButtonElement).disabled).should.be.false()
    for (const harness of pressable) {
      // the field, which can't be read-only, is disabled
      await the((harness.control as HTMLButtonElement).disabled).should.be.true()
    }
    // a radio group is disabled
    await the(form.plan.radioGroup.isDisabled).should.be.true()
    for (const option of [...options(form.tasks), ...options(form.size)]) {
      // so are a checkbox group and a toggle group
      await the((option as HTMLButtonElement).disabled).should.be.true()
    }
    // and a slider
    await the(form.volume.slider.isDisabled).should.be.true()
    // a rating is read-only
    await the(form.stars.rating.isReadonly).should.be.true()
    // and its stars still take focus
    await the(form.stars.rating.isDisabled).should.be.false()
    await form.stars.select(2)
    // but picking one changes nothing
    await the(model.stars).should.equal(null)
    // no field looks disabled
    await page.locate(page.disabledField).should.be.absent()
    await a11yAudit()

    mode.readonly = false
    mode.disabled = true
    await settled()
    for (const harness of [...textual, form.framework, ...pressable]) {
      // the field is disabled
      await the((harness.control as HTMLButtonElement).disabled).should.be.true()
    }
    await the(form.plan.radioGroup.isDisabled).should.be.true()
    for (const option of [...options(form.tasks), ...options(form.size)]) {
      await the((option as HTMLButtonElement).disabled).should.be.true()
    }
    await the(form.volume.slider.isDisabled).should.be.true()
    await the(form.stars.rating.isDisabled).should.be.true()
    await the(form.plan.isDisabled).should.be.true()
    for (const harness of [...textual, form.framework, ...pressable, form.volume, form.stars]) {
      // the field's Field looks disabled
      await page
        .attributeOf(page.slot('field', harness.element), 'data-disabled')
        .should.equal('true')
    }
    for (const harness of [form.plan, form.tasks, form.size]) {
      // and the field's FieldSet
      await page
        .attributeOf(page.slot('field-set', harness.element), 'data-disabled')
        .should.equal('true')
    }
    await a11yAudit()

    mode.disabled = false
    await settled()
    for (const harness of [...textual, form.framework]) {
      await the((harness.control as HTMLButtonElement).disabled).should.be.false()
      await page.attributeOf(harness.control, 'readonly').should.be.null()
    }
    for (const harness of pressable) {
      await the((harness.control as HTMLButtonElement).disabled).should.be.false()
    }
    await the(form.plan.radioGroup.isDisabled).should.be.false()
    await the(form.volume.slider.isDisabled).should.be.false()
    await the(form.stars.rating.isDisabled).should.be.false()
    await the(form.stars.rating.isReadonly).should.be.false()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Form, type ErrorMap } from '@ember-formwright/ember'
import type { FieldHarness } from '@ember-formwright/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { FieldGroup } from '@ember-joinery/ember'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { JoineryFieldLayout, setupJoineryForms } from '@ember-joinery/formwright'
import {
  CheckboxFieldHarness,
  InputFieldHarness,
  RadioGroupFieldHarness,
  SliderFieldHarness,
  SwitchFieldHarness,
} from '@ember-joinery/formwright/test-support'
import { the } from '@ember-joinery/test-support'
import { FieldLayout } from 'test-app/tests/helpers/harnesses/formwright/layout'

class Profile {
  @tracked name = ''
  @tracked bio = ''
  @tracked twoFactor = false
  @tracked terms = false
  @tracked plan: string | null = 'starter'
  @tracked volume = 50
}

const plans = [
  { id: 'starter', title: 'Starter', description: 'For everyday use.' },
  { id: 'pro', title: 'Pro', description: 'For advanced use.' },
]

const requireName = (model: Profile): ErrorMap =>
  model.name.length >= 3 ? {} : { name: ['Name must be at least 3 characters.'] }

const requireAll = (model: Profile): ErrorMap => ({
  ...(model.name ? {} : { name: ['Enter a name.', 'Name must be at least 3 characters.'] }),
  ...(model.terms ? {} : { terms: ['Accept the terms.'] }),
})

class ProfileForm extends FormHarness {
  static override formName = 'profile'
  @field(InputFieldHarness) declare name: InputFieldHarness
  @field(InputFieldHarness) declare bio: InputFieldHarness
  @field(SwitchFieldHarness) declare twoFactor: SwitchFieldHarness
  @field(CheckboxFieldHarness) declare terms: CheckboxFieldHarness
  @field(RadioGroupFieldHarness) declare plan: RadioGroupFieldHarness
  @field(SliderFieldHarness) declare volume: SliderFieldHarness
}

const box = (element: Element) => element.getBoundingClientRect()

const px = (value: number) => `${value}px`

module('Integration | formwright | layout', function (hooks) {
  setupRenderingTest(hooks)

  hooks.before(function () {
    setupJoineryForms()
  })

  test("a field is shadcn's Field: its label, control, hint and errors, in order", async function () {
    const model = new Profile()
    await render(
      <template>
        <Form @model={{model}} @name="profile" @validator={{requireName}} as |f|>
          <FieldGroup>
            <f.Field @for="name" @label="Name" @hint="Your public name." @placeholder="Ada" />
          </FieldGroup>
          <f.Submit>Save</f.Submit>
        </Form>
      </template>,
    )
    const form = new ProfileForm()
    const fieldElement = form.name.element
    const group = new FieldLayout(form.name)
    // the Field is the first child of Formwright's wrapper
    await the(group.element.parentElement === fieldElement).should.be.true()

    await group.attributeOf('element', 'role').should.equal('group')
    await group.classesOf('element').should.include('jn-field')
    await group.attributeOf('element', 'data-orientation').should.equal('vertical')
    await group.attributeOf('element', 'data-invalid').should.be.null()
    // the label, the control, then the hint; no error region while it is valid
    await group
      .read('childSlots')
      .should.eql(['field-label', 'fw-control-area', 'field-description'])

    await group.classesOf('label').should.include('jn-field-label')
    await group.attributeOf('label', 'data-slot').should.equal('field-label')
    await group.attributeOf('label', 'for').should.equal(form.name.control.id)
    await group.classesOf('control').should.include('jn-input')
    await group.attributeOf('control', 'data-slot').should.equal('input')
    await group.attributeOf('control', 'placeholder').should.equal('Ada')
    await group.textOf(group.slot('field-description')).should.equal('Your public name.')
    await the(form.name.label).should.equal('Name')
    await the(form.name.hint).should.equal('Your public name.')

    // Formwright's wrapper takes no box
    await the(getComputedStyle(fieldElement).display).should.equal('contents')
    // nor does the control's
    await group.styleOf('controlArea', 'display').should.equal('contents')
    await group.styleOf('element', 'flex-direction').should.equal('column')
    // the input is the field wide
    await the(box(form.name.control).width).should.equal(box(group.element).width)

    await form.name.fillIn('Al')
    await form.submit()

    await the(form.name.isInvalid).should.be.true()
    await group.attributeOf('element', 'data-invalid').should.equal('true')
    await the(form.name.errors).should.eql(['Name must be at least 3 characters.'])
    const error = group.slot('field-error')!
    await group.attributeOf(error, 'role').should.equal('alert')
    await group.classesOf(error).should.include('jn-field-error')
    // the error comes last
    await the(group.element.lastElementChild).should.equal(error)
    await group.attributeOf('control', 'aria-invalid').should.equal('true')
    // the input is described by its error
    await the(
      form.name.control.getAttribute('aria-describedby')!.split(' ').includes(error.id),
    ).should.be.true()
    // the field turns the error colour
    await group.styleOf(error, 'color').should.equal(await group.styleOf('element', 'color'))

    await form.name.fillIn('Ada')
    // the error clears as it is fixed
    await the(form.name.isInvalid).should.be.false()
    await group.locate(group.slot('field-error')).should.be.absent()
    await a11yAudit()
  })

  test('several errors show as a list, from the inline start', async function () {
    const model = new Profile()
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl">
            <Form @model={{model}} @name="profile" @validator={{requireAll}} as |f|>
              <f.Field @for="name" @label="Name" />
              <f.Submit>Save</f.Submit>
            </Form>
          </div>
        </DirectionProvider>
      </template>,
    )
    const form = new ProfileForm()
    await form.submit()
    await the(form.name.errors).should.eql(['Enter a name.', 'Name must be at least 3 characters.'])
    const style = getComputedStyle(new FieldLayout(form.name).errorList!)
    await the(style.listStyleType).should.equal('disc')
    await the(style.display).should.equal('flex')
    // right to left, its margin is on the right
    await the(style.marginRight).should.equal(px(16))
    await the(style.marginLeft).should.equal(px(0))
    await a11yAudit()
  })

  test('right to left, a field and the controls in it start from the right', async function () {
    const model = new Profile()
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl" style="width: 24rem">
            <Form @model={{model}} @name="profile" as |f|>
              <FieldGroup>
                <f.Field
                  @for="twoFactor"
                  @control="switch"
                  @label="Multi-factor authentication"
                  @hint="Secure your account."
                />
                <f.Field @for="terms" @control="checkbox" @label="Accept the terms" />
                <f.Field
                  @for="plan"
                  @control="radio"
                  @label="Plan"
                  @options={{plans}}
                  @optionLabel="title"
                  @storeKey={{true}}
                  as |field|
                >
                  <field.Control @variant="card" />
                </f.Field>
                <f.Field @for="volume" @control="slider" @label="Volume" @step={{10}} />
              </FieldGroup>
            </Form>
          </div>
        </DirectionProvider>
      </template>,
    )
    const form = new ProfileForm()
    const content = new FieldLayout(form.twoFactor).slot('field-content')!
    // a horizontal field puts its label and hint at the right, and the switch after them, to their left
    await the(box(form.twoFactor.control).right <= box(content).left).should.be.true()
    const label = new FieldLayout(form.terms).slot('field-label')!
    // a checkbox comes first, at the right of its label
    await the(box(form.terms.control).left >= box(label).right).should.be.true()
    for (const key of ['starter', 'pro']) {
      const radio = form.plan.radioGroup.item(key)
      const title = new FieldLayout(form.plan).cardContent(radio)!
      // the card's radio is at its left
      await the(box(radio).right <= box(title).left).should.be.true()
    }
    await form.plan.radioGroup.focus('starter')
    await form.plan.radioGroup.press('ArrowLeft')
    // the arrow keys flip: left is the next choice
    await the(model.plan).should.equal('pro')

    const track = form.volume.slider.part('track')
    const fromTheRight = (): number => {
      const thumb = box(form.volume.slider.thumb())
      return (box(track).right - (thumb.left + thumb.width / 2)) / box(track).width
    }
    // a slider at 50 sits at the middle
    await the(Math.abs(fromTheRight() - 0.5) < 0.05).should.be.true()
    await form.volume.press('ArrowLeft')
    // a slider steps up to the left
    await the(model.volume).should.equal(60)
    // its thumb is 60% of the way from the right
    await the(Math.abs(fromTheRight() - 0.6) < 0.05).should.be.true()
    await a11yAudit()
  })

  test('a switch goes after its label and hint, which share a FieldContent', async function () {
    const model = new Profile()
    await render(
      <template>
        <Form @model={{model}} @name="profile" as |f|>
          <f.Field
            @for="twoFactor"
            @control="switch"
            @label="Multi-factor authentication"
            @hint="Secure your account."
          />
        </Form>
      </template>,
    )
    const form = new ProfileForm()
    const group = new FieldLayout(form.twoFactor)
    await group.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await group.read('childSlots').should.eql(['field-content', 'fw-control-area'])
    await group.read('contentSlots').should.include('field-label')
    await group.read('contentSlots').should.include('field-description')
    await group.styleOf('element', 'flex-direction').should.equal('row')
    await group.attributeOf('control', 'role').should.equal('switch')

    await the(form.twoFactor.value).should.be.false()
    await form.twoFactor.toggle()
    await the(form.twoFactor.value).should.be.true()
    // the model has it
    await the(model.twoFactor).should.be.true()
    await the(form.twoFactor.isDirty).should.be.true()
    await a11yAudit()
  })

  test('a checkbox comes before its label, and its error joins the label in a FieldContent', async function () {
    const model = new Profile()
    await render(
      <template>
        <Form @model={{model}} @name="profile" @validator={{requireAll}} as |f|>
          <f.Field @for="name" @label="Name" />
          <f.Field @for="terms" @control="checkbox" @label="Accept the terms" />
          <f.Submit>Save</f.Submit>
        </Form>
      </template>,
    )
    const form = new ProfileForm()
    const group = new FieldLayout(form.terms)
    // the checkbox, then its label
    await group.read('childSlots').should.eql(['fw-control-area', 'field-label'])
    await form.submit()
    await group.read('childSlots').should.eql(['fw-control-area', 'field-content'])
    await the(form.terms.errors).should.eql(['Accept the terms.'])
    // beside a FieldContent, the checkbox comes down a pixel
    await the(getComputedStyle(form.terms.control).marginTop).should.equal(px(1))
    await form.terms.check()
    await the(model.terms).should.be.true()
    await the(form.terms.isInvalid).should.be.false()
    await a11yAudit()
  })

  test('a checkbox with a hint has its label and hint in a FieldContent from the start', async function () {
    const model = new Profile()
    await render(
      <template>
        <Form @model={{model}} @name="profile" as |f|>
          <f.Field
            @for="terms"
            @control="checkbox"
            @label="Accept the terms"
            @hint="You can change this later."
          />
        </Form>
      </template>,
    )
    const form = new ProfileForm()
    const group = new FieldLayout(form.terms)
    // the layout reads the Field's @hint (Formwright's field.args.hint) to know there is one
    await group.read('childSlots').should.eql(['fw-control-area', 'field-content'])
    await group.read('contentSlots').should.eql(['field-label', 'field-description'])
    await the(form.terms.hint).should.equal('You can change this later.')
    await a11yAudit()
  })

  test('a field or its form picks an orientation', async function () {
    const model = new Profile()
    await render(
      <template>
        <Form @model={{model}} @name="profile" @layout="joinery-horizontal" as |f|>
          <f.Field @for="name" @label="Name" />
          <f.Field
            @for="bio"
            @label="Bio"
            @layout={{component JoineryFieldLayout orientation="responsive"}}
          />
          <f.Field @for="terms" @control="checkbox" @label="Terms" @layout="joinery-vertical" />
          <f.Field
            @for="twoFactor"
            @control="switch"
            @label="Two-factor"
            @layout={{component JoineryFieldLayout labelClass="extra" controlFirst=true}}
          />
        </Form>
      </template>,
    )
    const form = new ProfileForm()
    const orientation = (harness: FieldHarness) =>
      new FieldLayout(harness).attributeOf('element', 'data-orientation')
    await orientation(form.name).should.equal('horizontal')
    await orientation(form.bio).should.equal('responsive')
    await orientation(form.terms).should.equal('vertical')
    const group = new FieldLayout(form.twoFactor)
    // @labelClass goes on the label
    await group.classesOf('label').should.include('extra')
    // @controlFirst puts the switch first
    await the(group.element.firstElementChild!.className).should.equal('fw-control-area')
    await a11yAudit()
  })
})

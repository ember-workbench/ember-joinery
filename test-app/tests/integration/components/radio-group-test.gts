import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Field, FieldLabel, RadioGroup } from '@ember-joinery/ember'
import { RadioGroupHarness, tab, the } from '@ember-joinery/test-support'
import { DottedRadioGroup, TestForm } from 'test-app/tests/helpers/harnesses/components/radio-group'

/** A colour as the browser resolves it, for comparing with a token. */
function resolved(color: string): string {
  const probe = document.createElement('span')
  probe.style.color = color
  getRootElement().append(probe)
  const value = getComputedStyle(probe).color
  probe.remove()
  return value
}

/** Where an element's centre is. */
function centre(element: Element): { x: number; y: number } {
  const box = element.getBoundingClientRect()
  return { x: Math.round(box.left + box.width / 2), y: Math.round(box.top + box.height / 2) }
}

module('Integration | components | radio-group', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's classes and slots, with a dot on the choice", async function () {
    await render(
      <template>
        <RadioGroup @name="spacing" @defaultValue="comfortable" aria-label="Spacing" as |group|>
          <group.Item @value="default" id="r1" />
          <label for="r1">Default</label>
          <group.Item @value="comfortable" id="r2" />
          <label for="r2">Comfortable</label>
        </RadioGroup>
      </template>,
    )
    const spacing = new DottedRadioGroup('spacing')
    await spacing.classesOf().should.include('jn-radio-group')
    await spacing.attributeOf('element', 'data-slot').should.equal('radio-group')
    await spacing.attributeOf('element', 'role').should.equal('radiogroup')
    for (const item of spacing.items) {
      await spacing.classesOf(item).should.include('jn-radio-group-item')
      await spacing.classesOf(item).should.include('group/radio-group-item')
      await spacing.classesOf(item).should.include('peer')
      await spacing.attributeOf(item, 'data-slot').should.equal('radio-group-item')
    }
    await spacing.read('value').should.equal('comfortable')
    await spacing.read('labelOf', 'default').should.equal('Default')
    const indicators = spacing.indicators
    await the(indicators).should.have.length(1)
    await spacing.classesOf(indicators[0]!).should.include('jn-radio-group-indicator')
    // on the chosen item
    await the(spacing.item('comfortable').contains(indicators[0]!)).should.be.true()
    await spacing.read('icons').should.have.length(1)
    await a11yAudit()
  })

  test('its style sheet lays it out and draws the ring and dot, without Tailwind', async function () {
    await render(
      <template>
        <RadioGroup @name="plan" @defaultValue="b" aria-label="Plan" as |group|>
          <group.Item @value="a" aria-label="A" />
          <group.Item @value="b" aria-label="B" />
          <group.Item @value="c" aria-invalid="true" aria-label="C" />
          <group.Item @value="d" @disabled={{true}} aria-label="D" />
        </RadioGroup>
      </template>,
    )
    const plan = new DottedRadioGroup('plan')
    // grid gap-2
    await plan.styleOf('element', 'display').should.equal('grid')
    await plan.styleOf('element', 'row-gap').should.equal('8px')

    const ring = plan.item('a')
    // size-4
    await plan.styleOf(ring, 'width').should.equal('16px')
    // aspect-square
    await plan.styleOf(ring, 'height').should.equal('16px')
    await plan.styleOf(ring, 'border-top-width').should.equal('1px')
    await plan.styleOf(ring, 'border-top-color').should.equal(resolved('var(--input)'))
    const radius = Number.parseFloat(await plan.styleOf(ring, 'border-top-left-radius'))
    // rounded-full
    await the(radius).should.be.above(1000)

    const chosen = plan.item('b')
    await plan.styleOf(chosen, 'background-color').should.equal(resolved('var(--primary)'))
    const dot = plan.dotOf('b')
    // size-2
    await plan.styleOf(dot, 'width').should.equal('8px')
    await plan.styleOf(dot, 'background-color').should.equal(resolved('var(--primary-foreground)'))
    // the dot is centred
    await the(centre(dot)).should.eql(centre(plan.item('b')))

    await plan
      .styleOf(plan.item('c'), 'border-top-color')
      .should.equal(resolved('var(--destructive)'))
    await plan.read('isItemInvalid', 'c').should.be.true()
    await plan.styleOf(plan.item('d'), 'opacity').should.equal('0.5')
    await a11yAudit()
  })

  test('controlled, uncontrolled, and the keyboard', async function () {
    class State {
      @tracked value: string | null = 'monthly'
    }
    const state = new State()
    const change = (value: string) => (state.value = value)
    await render(
      <template>
        <RadioGroup
          @name="plan"
          @value={{state.value}}
          @onValueChange={{change}}
          aria-label="Plan"
          as |group|
        >
          <group.Item @value="monthly" aria-label="Monthly" />
          <group.Item @value="yearly" aria-label="Yearly" />
          <group.Item @value="lifetime" aria-label="Lifetime" />
        </RadioGroup>
      </template>,
    )
    const plan = new RadioGroupHarness('plan')
    await tab()
    // Tab enters on the choice
    await plan.read('focused').should.equal('monthly')
    await plan.press('ArrowDown')
    // an arrow moves the choice
    await the(state.value).should.equal('yearly')
    await plan.choose('lifetime')
    await the(state.value).should.equal('lifetime')
    state.value = 'monthly'
    await settled()
    // it follows @value
    await plan.read('value').should.equal('monthly')
    await a11yAudit()
  })

  test('RTL: the dot stays centred, and the left arrow moves forward', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <RadioGroup @name="rtl" @defaultValue="default" aria-label="التباعد" as |group|>
            <group.Item @value="default" aria-label="افتراضي" />
            <group.Item @value="comfortable" aria-label="مريح" />
          </RadioGroup>
        </DirectionProvider>
      </template>,
    )
    const rtl = new DottedRadioGroup('rtl')
    const dot = rtl.dotOf('default')
    // start-1/2 with rtl:translate-x-1/2
    await the(centre(dot)).should.eql(centre(rtl.item('default')))
    await rtl.focus('default')
    await rtl.press('ArrowLeft')
    await rtl.read('value').should.equal('comfortable')
    await a11yAudit()
  })

  test('the harness finds items inside a Field, whether the group has its own id or yours', async function () {
    // Each item is named with aria-label: axe reads no name through the field's role="group"
    // inside the label, though browsers do (see radio-group-choice-card).
    await render(
      <template>
        <RadioGroup @name="ours" @defaultValue="pro" aria-label="Ours" as |group|>
          <FieldLabel for="ours-pro">
            <Field @orientation="horizontal">
              <group.Item @value="pro" id="ours-pro" aria-label="Pro" />
              Pro
            </Field>
          </FieldLabel>
        </RadioGroup>
        <RadioGroup @name="yours" @defaultValue="plus" id="plans" aria-label="Yours" as |group|>
          <FieldLabel for="yours-plus">
            <Field @orientation="horizontal">
              <group.Item @value="plus" id="yours-plus" aria-label="Plus" />
              Plus
            </Field>
          </FieldLabel>
          <FieldLabel for="yours-team">
            <Field @orientation="horizontal">
              <group.Item @value="team" id="yours-team" aria-label="Team" />
              Team
            </Field>
          </FieldLabel>
        </RadioGroup>
      </template>,
    )
    await new RadioGroupHarness('ours').read('options').should.eql(['pro'])
    const yours = new RadioGroupHarness('yours')
    // the caller’s id wins
    await yours.attributeOf('element', 'id').should.equal('plans')
    await yours.attributeOf(yours.item('plus'), 'data-test-jn-owner').should.equal('plans')
    // its items follow it
    await yours.read('options').should.eql(['plus', 'team'])
    await yours.read('value').should.equal('plus')
    await yours.choose('team')
    await yours.read('value').should.equal('team')
    await a11yAudit()
  })

  test('in a form, @as and the harness', async function (assert) {
    await render(
      <template>
        <form id="prefs" data-test-prefs>
          <RadioGroup
            @name="notify"
            @formName="notify"
            @required={{true}}
            aria-label="Notify"
            as |group|
          >
            <group.Item @value="email" aria-label="Email" />
            <group.Item @value="sms" @as="span" tabindex="-1" aria-label="SMS" />
          </RadioGroup>
        </form>
      </template>,
    )

    const notify = new RadioGroupHarness('notify')
    await notify.read('isRequired').should.be.true()
    await notify.read('isDisabled').should.be.false()
    await notify.read('orientation').should.be.null()
    await notify.read('options').should.eql(['email', 'sms'])
    await notify.tagNameOf(notify.item('sms')).should.equal('span')
    await notify.classesOf(notify.item('sms')).should.include('jn-radio-group-item')
    await notify.attributeOf(notify.inputOf('email'), 'name').should.equal('notify')
    await notify.choose('sms')
    await notify.read('isChecked', 'sms').should.be.true()
    await notify.read('isChecked', 'email').should.be.false()
    await new TestForm('prefs').read('entries').should.eql([['notify', 'sms']])
    await notify.read('tabStop').should.equal('sms')
    assert.throws(() => notify.item('fax'), /no "item" part "fax"/)
    await a11yAudit()
  })
})

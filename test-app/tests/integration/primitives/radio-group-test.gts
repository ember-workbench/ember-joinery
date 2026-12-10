import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { RadioGroup } from '@ember-joinery/primitives/radio-group'
import { RadioGroupHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { TestForm } from 'test-app/tests/helpers/harnesses/primitives/radio-group'

const SPACINGS = ['default', 'comfortable', 'compact']

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | primitives | radio-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a radiogroup of radio buttons, with aria-checked and data-state', async function () {
    await render(
      <template>
        <RadioGroup @name="spacing" @defaultValue="comfortable" aria-label="Spacing" as |group|>
          {{#each SPACINGS as |value|}}
            <group.Item @value={{value}} id="r-{{value}}" as |item|>
              <item.Indicator>●</item.Indicator>
            </group.Item>
            <label for="r-{{value}}">{{value}}</label>
          {{/each}}
          <output data-test-output>{{group.value}}</output>
        </RadioGroup>
      </template>,
    )
    const spacing = new RadioGroupHarness('spacing')
    await spacing.attributeOf('element', 'role').should.equal('radiogroup')
    await spacing.attributeOf('element', 'dir').should.be.null()
    await spacing.read('options').should.eql(SPACINGS)
    await spacing.read('value').should.equal('comfortable')
    await spacing.read('label').should.equal('Spacing')
    await spacing.read('labelOf', 'compact').should.equal('compact')
    for (const value of SPACINGS) {
      const checked = value === 'comfortable'
      const item = spacing.item(value)
      await spacing.tagNameOf(item).should.equal('button')
      await spacing.attributeOf(item, 'type').should.equal('button')
      await spacing.attributeOf(item, 'role').should.equal('radio')
      await spacing.attributeOf(item, 'value').should.equal(value)
      await spacing.attributeOf(item, 'aria-checked').should.equal(String(checked))
      await spacing.attributeOf(item, 'data-state').should.equal(checked ? 'checked' : 'unchecked')
    }
    // one mark, on the choice
    await the(spacing.parts('indicator')).should.have.length(1)
    // it yields its value
    await fixture('output').textOf().should.equal('comfortable')
    await a11yAudit()
  })

  test('uncontrolled and controlled: a click chooses, and @onValueChange hears it', async function () {
    class State {
      @tracked plan: string | null = 'monthly'
    }
    const state = new State()
    const heard: string[] = []
    const change = (value: string) => {
      heard.push(value)
      state.plan = value
    }
    await render(
      <template>
        <RadioGroup @name="mine" aria-label="Mine" as |group|>
          <group.Item @value="a" aria-label="A" />
          <group.Item @value="b" aria-label="B" />
        </RadioGroup>
        <RadioGroup
          @name="plan"
          @value={{state.plan}}
          @onValueChange={{change}}
          aria-label="Plan"
          as |group|
        >
          <group.Item @value="monthly" aria-label="Monthly" />
          <group.Item @value="yearly" aria-label="Yearly" />
        </RadioGroup>
      </template>,
    )
    const mine = new RadioGroupHarness('mine')
    // nothing is chosen by default
    await mine.read('value').should.be.null()
    await mine.choose('b')
    await mine.read('value').should.equal('b')
    await mine.choose('b')
    // a chosen radio stays chosen
    await mine.read('value').should.equal('b')

    const plan = new RadioGroupHarness('plan')
    await plan.choose('yearly')
    await the(heard).should.eql(['yearly'])
    await plan.read('value').should.equal('yearly')
    await plan.choose('yearly')
    // no change, no call
    await the(heard).should.eql(['yearly'])
    state.plan = null
    await settled()
    // it follows @value, null included
    await plan.read('value').should.be.null()
    await a11yAudit()
  })

  test('keyboard: one tab stop, on the choice; the arrows move and choose, and go round', async function () {
    await render(
      <template>
        <button type="button" id="before" data-test-before>Before</button>
        <RadioGroup @name="spacing" @defaultValue="comfortable" aria-label="Spacing" as |group|>
          {{#each SPACINGS as |value|}}
            <group.Item @value={{value}} aria-label={{value}} />
          {{/each}}
        </RadioGroup>
        <button type="button" id="after" data-test-after>After</button>
      </template>,
    )
    const spacing = new RadioGroupHarness('spacing')
    await fixture('before').locate().click()
    await tab()
    // Tab enters on the chosen item
    await spacing.read('focused').should.equal('comfortable')

    await spacing.press('ArrowDown')
    await spacing.read('focused').should.equal('compact')
    // the arrow chose it too
    await spacing.read('value').should.equal('compact')
    await spacing.press('ArrowRight')
    // and went round, as Radix loops
    await spacing.read('value').should.equal('default')
    await spacing.press('ArrowUp')
    await spacing.read('value').should.equal('compact')
    await spacing.press('ArrowLeft')
    await spacing.read('value').should.equal('comfortable')

    await spacing.press('Home')
    // Home moves to the first
    await spacing.read('focused').should.equal('default')
    // without choosing it, as in Radix
    await spacing.read('value').should.equal('comfortable')
    // Enter is cancelled: only Space chooses
    await the(await spacing.press('Enter')).should.be.true()
    await spacing.read('value').should.equal('comfortable')

    await tab()
    // Tab leaves the group
    await fixture('after').isFocusedAt().should.be.true()
    await tab({ shift: true })
    // and comes back to the item focused last, as in Radix
    await spacing.read('focused').should.equal('default')
    await spacing.press('ArrowDown')
    await tab()
    await tab({ shift: true })
    // which is the choice, once an arrow has moved
    await spacing.read('focused').should.equal('comfortable')
    await a11yAudit()
  })

  test('disabled items are passed over, and a disabled group takes no focus', async function () {
    await render(
      <template>
        <RadioGroup @name="options" @defaultValue="option2" aria-label="Options" as |group|>
          <group.Item @value="option1" @disabled={{true}} aria-label="Disabled" />
          <group.Item @value="option2" aria-label="Option 2" />
          <group.Item @value="option3" aria-label="Option 3" />
        </RadioGroup>
        <RadioGroup @name="off" @disabled={{true}} aria-label="Off" as |group|>
          <group.Item @value="x" aria-label="X" />
        </RadioGroup>
      </template>,
    )
    const options = new RadioGroupHarness('options')
    await options.read('isItemDisabled', 'option1').should.be.true()
    await options.attributeOf(options.item('option1'), 'data-disabled').should.equal('')
    await options.focus('option2')
    await options.press('ArrowUp')
    // up from the second goes round, past the first
    await options.read('value').should.equal('option3')
    await options.choose('option1').catch(() => undefined)
    // a disabled item ignores clicks
    await options.read('value').should.equal('option3')

    const off = new RadioGroupHarness('off')
    await off.read('isDisabled').should.be.true()
    await off.read('isItemDisabled', 'x').should.be.true()
    await off.attributeOf('element', 'tabindex').should.equal('-1')
    await a11yAudit()
  })

  test('@orientation and @loop narrow the keys', async function () {
    await render(
      <template>
        <RadioGroup
          @name="row"
          @orientation="horizontal"
          @loop={{false}}
          @defaultValue="a"
          aria-label="Row"
          as |group|
        >
          <group.Item @value="a" aria-label="A" />
          <group.Item @value="b" aria-label="B" />
        </RadioGroup>
      </template>,
    )
    const row = new RadioGroupHarness('row')
    await row.read('orientation').should.equal('horizontal')
    await row.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await row.focus('a')
    await row.press('ArrowDown')
    // up and down do nothing across a row
    await row.read('value').should.equal('a')
    await row.press('ArrowLeft')
    // and it stops at the ends
    await row.read('value').should.equal('a')
    await row.press('ArrowRight')
    await row.read('value').should.equal('b')
    await a11yAudit()
  })

  test('RTL: the left arrow moves forward', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <RadioGroup @name="rtl" @defaultValue="a" aria-label="RTL" as |group|>
            <group.Item @value="a" aria-label="A" />
            <group.Item @value="b" aria-label="B" />
          </RadioGroup>
        </DirectionProvider>
        <RadioGroup @name="own" @dir="rtl" @defaultValue="a" aria-label="Own" as |group|>
          <group.Item @value="a" aria-label="A" />
          <group.Item @value="b" aria-label="B" />
        </RadioGroup>
      </template>,
    )
    const rtl = new RadioGroupHarness('rtl')
    await rtl.focus('a')
    await rtl.press('ArrowLeft')
    await rtl.read('value').should.equal('b')

    const own = new RadioGroupHarness('own')
    // @dir sets the direction itself
    await own.attributeOf('element', 'dir').should.equal('rtl')
    await own.focus('a')
    await own.press('ArrowLeft')
    await own.read('value').should.equal('b')
    await a11yAudit()
  })

  test("in a form: hidden radios submit the choice under the group's @formName", async function () {
    let changes = 0
    const counted = () => changes++
    await render(
      <template>
        <form id="plans" data-test-plans {{on "change" counted}}>
          <RadioGroup @name="plan" @formName="plan" @required={{true}} aria-label="Plan" as |group|>
            <group.Item @value="monthly" aria-label="Monthly" />
            <group.Item @value="yearly" aria-label="Yearly" />
          </RadioGroup>
        </form>
      </template>,
    )

    const plans = new TestForm('plans')
    const plan = new RadioGroupHarness('plan')
    await plan.read('isRequired').should.be.true()
    await plan.attributeOf(plan.inputOf('monthly'), 'type').should.equal('radio')
    await plan.attributeOf(plan.inputOf('monthly'), 'name').should.equal('plan')
    await plan.attributeOf(plan.inputOf('yearly'), 'value').should.equal('yearly')
    // a required group needs a choice
    await plans.read('isValid').should.be.false()

    await plan.choose('yearly')
    await plans.read('isValid').should.be.true()
    await plans.read('entries').should.eql([['plan', 'yearly']])
    await plan.choose('monthly')
    await plans.read('entries').should.eql([['plan', 'monthly']])
    // one change for each choice, from the radio chosen
    await the(changes).should.equal(2)
    await a11yAudit()
  })
})

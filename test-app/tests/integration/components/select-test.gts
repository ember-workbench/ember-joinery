import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Field, FieldLabel, Select } from '@ember-joinery/ember'
import { SelectHarness, pressKey, the } from '@ember-joinery/test-support'
import { SelectParts } from 'test-app/tests/helpers/harnesses/components/select'

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

const rect = (element: Element) => element.getBoundingClientRect()

/** The colour a token resolves to, as computed styles report colours. */
function token(name: string): string {
  const probe = document.createElement('div')
  probe.style.setProperty('color', `var(${name})`)
  document.body.append(probe)
  const color = getComputedStyle(probe).color
  probe.remove()
  return color
}

/** Ends the content's entry animation, so its computed style is the resting one. */
function finishAnimations(element: Element) {
  for (const animation of element.getAnimations({ subtree: true })) animation.finish()
}

/** Checks that `actual` is within 1px of `expected`. */
async function near(actual: number, expected: number): Promise<void> {
  await the(Math.abs(actual - expected)).should.not.be.above(1)
}

const fruits = [
  { value: 'apple', label: 'Apple' },
  { value: 'banana', label: 'Banana' },
  { value: 'blueberry', label: 'Blueberry' },
]

const many = Array.from({ length: 40 }, (_, index) => ({
  value: `item-${index}`,
  label: `Item ${index}`,
}))

module('Integration | components | select', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream’s classes and slots, and the placeholder while nothing is chosen', async function () {
    await render(
      <template>
        <Select @name="fruit" as |s|>
          <s.Trigger class="w-48" aria-label="Fruit">
            <s.Value @placeholder="Select a fruit" />
          </s.Trigger>
          <s.Content>
            <s.Group>
              <s.Label>Fruits</s.Label>
              {{#each fruits as |fruit|}}
                <s.Item @value={{fruit.value}}>{{fruit.label}}</s.Item>
              {{/each}}
            </s.Group>
          </s.Content>
        </Select>
      </template>,
    )
    const select = new SelectParts('fruit')
    await select.classesOf('trigger').should.include('jn-select-trigger')
    // your class adds to it
    await select.classesOf('trigger').should.include('w-48')
    await select.attributeOf('trigger', 'data-slot').should.equal('select-trigger')
    await select.attributeOf('trigger', 'data-size').should.equal('default')
    await select.attributeOf('trigger', 'role').should.equal('combobox')
    await select.attributeOf('trigger', 'data-placeholder').should.equal('')
    await select.textOf(select.valueSlot).should.equal('Select a fruit')
    const icon = select.triggerIcon
    await select.classesOf(icon).should.include('jn-select-trigger-icon')
    await select.attributeOf(icon, 'aria-hidden').should.equal('true')
    await select.read('valueText').should.equal('Select a fruit')

    await select.open()
    const content = select.content!
    await select.classesOf(content).should.include('jn-select-content')
    await select.classesOf(content).should.include('jn-menu-target')
    // opaque, as ui.shadcn.com shows it
    await select.classesOf(content).should.not.include('jn-menu-translucent')
    await select.attributeOf(content, 'data-slot').should.equal('select-content')
    await select.attributeOf(content, 'data-align-trigger').should.equal('true')
    await select.attributeOf('contentViewport', 'data-position').should.equal('item-aligned')
    await select.classesOf('firstGroup').should.include('jn-select-group')
    const label = select.firstLabel
    await select.classesOf(label).should.include('jn-select-label')
    await select.textOf(label).should.equal('Fruits')
    await select.classesOf(select.option('apple')).should.include('jn-select-item')
    await select.attributeOf(select.option('apple'), 'data-slot').should.equal('select-item')
    await select.locate(select.indicatorOf('apple')).should.not.be.absent()
    await select.read('groups').should.eql(['Fruits'])
    await a11yAudit()
  })

  test('its style sheet sizes and colours the trigger, without Tailwind', async function () {
    await render(
      <template>
        <Select as |s|>
          <s.Trigger aria-label="Fruit"><s.Value @placeholder="Select a fruit" /></s.Trigger>
          <s.Content><s.Item @value="apple">Apple</s.Item></s.Content>
        </Select>
        <Select @defaultValue="apple" as |s|>
          <s.Trigger @size="sm" aria-label="Small"><s.Value /></s.Trigger>
          <s.Content><s.Item @value="apple">Apple</s.Item></s.Content>
        </Select>
      </template>,
    )
    const [select, small] = SelectParts.findAll()
    // h-8
    await select!.styleOf('trigger', 'height').should.equal('32px')
    await select!.styleOf('trigger', 'display').should.equal('flex')
    // border
    await select!.styleOf('trigger', 'border-top-width').should.equal('1px')
    // border-input
    await select!.styleOf('trigger', 'border-top-color').should.equal(token('--input'))
    // rounded-lg
    await select!.styleOf('trigger', 'border-top-left-radius').should.equal('10px')
    // ps-2.5
    await select!.styleOf('trigger', 'padding-inline-start').should.equal('10px')
    // pe-2
    await select!.styleOf('trigger', 'padding-inline-end').should.equal('8px')
    // gap-1.5
    await select!.styleOf('trigger', 'column-gap').should.equal('6px')
    // text-sm
    await the(px(await select!.styleOf('trigger', 'font-size'))).should.equal(14)
    await select!.styleOf('trigger', 'white-space').should.equal('nowrap')
    // the placeholder is muted
    await select!.styleOf('trigger', 'color').should.equal(token('--muted-foreground'))
    const icon = select!.chevron
    // size-4
    await select!.styleOf(icon, 'width').should.equal('16px')
    await select!.styleOf(icon, 'color').should.equal(token('--muted-foreground'))
    // data-[size=sm]:h-7
    await small!.styleOf('trigger', 'height').should.equal('28px')
    // a chosen value isn’t muted
    await small!.styleOf('trigger', 'color').should.not.equal(token('--muted-foreground'))
    await a11yAudit()
  })

  test('item-aligned: the chosen option sits over the value, and the options are styled', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 240px; left: 300px">
          <Select @defaultValue="banana" as |s|>
            <s.Trigger class="w-48" aria-label="Fruit"><s.Value /></s.Trigger>
            <s.Content>
              <s.Group>
                <s.Label>Fruits</s.Label>
                {{#each fruits as |fruit|}}
                  <s.Item @value={{fruit.value}}>{{fruit.label}}</s.Item>
                {{/each}}
              </s.Group>
              <s.Separator />
              <s.Group><s.Item @value="carrot">Carrot</s.Item></s.Group>
            </s.Content>
          </Select>
        </div>
      </template>,
    )
    const select = new SelectParts()
    await select.open()
    const content = select.content!
    finishAnimations(content)
    await select.read('position').should.equal('item-aligned')
    const value = rect(select.queryPart('value')!)
    const bananaText = await select.boxOf(select.optionTextOf('banana'))
    // the option’s text starts where the value does
    await near(bananaText.left, value.left)
    // on the same line
    await near(bananaText.top + bananaText.height / 2, value.top + value.height / 2)

    // min-w-36
    await select.styleOf(content, 'min-width').should.equal('144px')
    // rounded-lg
    await select.styleOf(content, 'border-top-left-radius').should.equal('10px')
    // bg-popover
    await select.styleOf(content, 'background-color').should.equal(token('--popover'))
    // shadow-md and its ring
    await select.styleOf(content, 'box-shadow').should.not.equal('none')
    // no animation over the trigger
    await select.styleOf(content, 'animation-name').should.equal('none')

    const item = select.option('apple')
    // py-1
    await select.styleOf(item, 'padding-top').should.equal('4px')
    // ps-1.5
    await select.styleOf(item, 'padding-inline-start').should.equal('6px')
    // pe-8
    await select.styleOf(item, 'padding-inline-end').should.equal('32px')
    // rounded-md
    await select.styleOf(item, 'border-top-left-radius').should.equal('8px')
    // text-sm
    await the(px(await select.styleOf(item, 'font-size'))).should.equal(14)
    // focus:bg-accent
    await select
      .styleOf(select.option('banana'), 'background-color')
      .should.equal(token('--accent'))
    const indicator = select.indicatorOf('banana')
    await select.styleOf(indicator, 'position').should.equal('absolute')
    // size-4
    await select.styleOf(indicator, 'width').should.equal('16px')
    // a check mark on the chosen option
    await select.locate(select.checkOf('banana')).should.not.be.absent()
    await select.locate(select.checkOf('apple')).should.be.absent()

    const label = select.firstLabel
    // text-xs
    await the(px(await select.styleOf(label, 'font-size'))).should.equal(12)
    await select.styleOf(label, 'color').should.equal(token('--muted-foreground'))
    // p-1
    await select.styleOf('firstGroup', 'padding-top').should.equal('4px')
    const separator = select.separator
    // h-px
    await select.styleOf(separator, 'height').should.equal('1px')
    // bg-border
    await select.styleOf(separator, 'background-color').should.equal(token('--border'))
    await a11yAudit()
  })

  test('popper: below the trigger, centred, 4px off, the viewport as wide as the trigger', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 120px; left: 300px">
          <Select as |s|>
            <s.Trigger style="width: 192px" aria-label="Fruit">
              <s.Value @placeholder="Pick" />
            </s.Trigger>
            <s.Content @position="popper">
              {{#each fruits as |fruit|}}
                <s.Item @value={{fruit.value}}>{{fruit.label}}</s.Item>
              {{/each}}
            </s.Content>
          </Select>
        </div>
      </template>,
    )
    const select = new SelectParts()
    await select.open()
    const content = select.content!
    finishAnimations(content)
    await select.read('position').should.equal('popper')
    await select.attributeOf(content, 'data-align-trigger').should.equal('false')
    await select.attributeOf(content, 'data-side').should.equal('bottom')
    const viewport = select.contentViewport
    await select.attributeOf(viewport, 'data-position').should.equal('popper')
    const t = rect(select.trigger)
    const c = rect(content)
    // below, translate-y-1 (4px) off it
    await near(c.top, t.bottom + 4)
    // centred, as upstream’s align
    await near(c.left + c.width / 2, t.left + t.width / 2)
    // min-w-(--radix-select-trigger-width)
    await the((await select.boxOf(viewport)).width).should.not.be.below(t.width - 1)
    await a11yAudit()
  })

  test('in a Field, the field sizes the trigger, as upstream’s does with no root element', async function () {
    await render(
      <template>
        <div style="width: 320px">
          <Field @name="vertical">
            <FieldLabel for="vertical-fruit">Fruit</FieldLabel>
            <Select @name="vertical" as |s|>
              <s.Trigger id="vertical-fruit"><s.Value @placeholder="Fruit" /></s.Trigger>
              <s.Content><s.Item @value="apple">Apple</s.Item></s.Content>
            </Select>
          </Field>
          <Field @name="horizontal" @orientation="horizontal">
            <FieldLabel for="horizontal-fruit">Fruit</FieldLabel>
            <Select @name="horizontal" as |s|>
              <s.Trigger id="horizontal-fruit"><s.Value @placeholder="Fruit" /></s.Trigger>
              <s.Content><s.Item @value="apple">Apple</s.Item></s.Content>
            </Select>
          </Field>
        </div>
      </template>,
    )
    const vertical = new SelectHarness('vertical').trigger
    // a vertical field stretches it (*:w-full)
    await the(vertical.offsetWidth).should.equal(320)
    const horizontal = new SelectHarness('horizontal').trigger
    // a horizontal field leaves its w-fit
    await the(horizontal.offsetWidth).should.be.below(160)
    await a11yAudit()
  })

  test('aria-invalid on the trigger draws the destructive border', async function () {
    await render(
      <template>
        <Select as |s|>
          <s.Trigger aria-label="Fruit" aria-invalid="true"><s.Value
              @placeholder="Pick"
            /></s.Trigger>
          <s.Content><s.Item @value="apple">Apple</s.Item></s.Content>
        </Select>
      </template>,
    )
    const select = new SelectHarness()
    await select.read('isInvalid').should.be.true()
    await select.styleOf('trigger', 'border-top-color').should.equal(token('--destructive'))
    await a11yAudit()
  })

  test('disabled: the trigger is half-faded and can’t open; a disabled option is too', async function () {
    await render(
      <template>
        <Select @disabled={{true}} @name="off" as |s|>
          <s.Trigger aria-label="Fruit"><s.Value @placeholder="Pick" /></s.Trigger>
          <s.Content><s.Item @value="apple">Apple</s.Item></s.Content>
        </Select>
        <Select @name="on" as |s|>
          <s.Trigger aria-label="Fruit"><s.Value @placeholder="Pick" /></s.Trigger>
          <s.Content>
            <s.Item @value="apple">Apple</s.Item>
            <s.Item @value="grapes" @disabled={{true}}>Grapes</s.Item>
          </s.Content>
        </Select>
      </template>,
    )
    const off = new SelectHarness('off')
    await off.read('isDisabled').should.be.true()
    // disabled:opacity-50
    await off.styleOf('trigger', 'opacity').should.equal('0.5')
    const on = new SelectHarness('on')
    await on.open()
    await on.read('isOptionDisabled', 'grapes').should.be.true()
    await on.styleOf(on.option('grapes'), 'opacity').should.equal('0.5')
    await on.styleOf(on.option('grapes'), 'pointer-events').should.equal('none')
    await a11yAudit()
  })

  test('right to left: the padding and the check mark flip, and the text lines up at the right', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 240px; left: 300px">
          <DirectionProvider @dir="rtl">
            <Select @defaultValue="banana" as |s|>
              <s.Trigger class="w-32" aria-label="فاكهة"><s.Value /></s.Trigger>
              <s.Content>
                <s.Item @value="apple">تفاح</s.Item>
                <s.Item @value="banana">موز</s.Item>
              </s.Content>
            </Select>
          </DirectionProvider>
        </div>
      </template>,
    )
    const select = new SelectParts()
    // ps-2.5 is on the right
    await select.styleOf('trigger', 'padding-right').should.equal('10px')
    await select.styleOf('trigger', 'padding-left').should.equal('8px')
    await select.open()
    const option = select.option('banana')
    const indicator = await select.boxOf(select.indicatorOf('banana'))
    // the check is at the left
    await the(indicator.left).should.be.below(rect(option).left + rect(option).width / 2)
    const value = rect(select.queryPart('value')!)
    const text = await select.boxOf(select.optionTextOf('banana'))
    // the option’s text ends where the value does
    await near(text.right, value.right)
    await pressKey('ArrowUp')
    await select.isFocusedAt(select.option('apple')).should.be.true()
    await a11yAudit()
  })

  test('many options: the content fits the viewport, and the scroll buttons show their chevrons', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 20px; left: 300px">
          <Select @defaultValue="item-0" as |s|>
            <s.Trigger class="w-48" aria-label="Item"><s.Value /></s.Trigger>
            <s.Content>
              {{#each many as |item|}}<s.Item @value={{item.value}}>{{item.label}}</s.Item>{{/each}}
            </s.Content>
          </Select>
        </div>
      </template>,
    )
    const select = new SelectParts()
    await select.open()
    await settled()
    await select.read('canScrollUp').should.be.false()
    // more below
    await select.read('canScrollDown').should.be.true()
    const down = select.part('scroll-down-button')
    await select.classesOf(down).should.include('jn-select-scroll-down-button')
    await select.attributeOf(down, 'data-slot').should.equal('select-scroll-down-button')
    const chevron = select.scrollDownChevron
    // a chevron
    await select.locate(chevron).should.not.be.absent()
    await select.styleOf(chevron, 'width').should.equal('16px')
    // the content stays inside the viewport
    await the(rect(select.content!).bottom).should.not.be.above(window.innerHeight)
    await pressKey('End')
    await settled()
    await select.isFocusedAt(select.option('item-39')).should.be.true()
    // now there are options above
    await select.read('canScrollUp').should.be.true()
    await a11yAudit()
  })

  test('controlled: the value it is given, and each choice the user makes', async function () {
    class State {
      @tracked value = 'apple'
      choices: string[] = []
      choose = (value: string) => {
        this.choices.push(value)
        this.value = value
      }
    }
    const state = new State()
    await render(
      <template>
        <Select @value={{state.value}} @onValueChange={{state.choose}} as |s|>
          <s.Trigger aria-label="Fruit"><s.Value /></s.Trigger>
          <s.Content>
            {{#each fruits as |fruit|}}<s.Item
                @value={{fruit.value}}
              >{{fruit.label}}</s.Item>{{/each}}
          </s.Content>
        </Select>
      </template>,
    )
    const select = new SelectHarness()
    await select.read('valueText').should.equal('Apple')
    await select.select('blueberry')
    await the(state.choices).should.eql(['blueberry'])
    await select.read('valueText').should.equal('Blueberry')
    await select.openWithKeyboard('ArrowDown')
    await select.isFocusedAt(select.option('blueberry')).should.be.true()
    await select.typeahead('a')
    await select.isFocusedAt(select.option('apple')).should.be.true()
    await pressKey('Enter')
    await the(state.choices).should.eql(['blueberry', 'apple'])
    await a11yAudit()
  })
})

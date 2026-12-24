import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ChevronsUpDown } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { NativeSelect } from '@ember-joinery/ember'
import { IconHarness, NativeSelectHarness, tab, the } from '@ember-joinery/test-support'
import { NativeSelectParts } from 'test-app/tests/helpers/harnesses/components/native-select'

const px = (value: string) => Number.parseFloat(value)

module('Integration | components | native-select', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a native select in a wrapper, with upstream classes and data attributes', async function () {
    await render(
      <template>
        <NativeSelect aria-label="Status" as |s|>
          <s.Option @value="">Select status</s.Option>
          <s.Option @value="todo">Todo</s.Option>
          <s.Option @value="done">Done</s.Option>
        </NativeSelect>
      </template>,
    )
    const harness = new NativeSelectHarness()
    await harness.tagNameOf().should.equal('div')
    await harness.classesOf().should.include('jn-native-select-wrapper')
    await harness.classesOf().should.include('group/native-select')
    await harness.attributeOf('element', 'data-slot').should.equal('native-select-wrapper')
    await harness.attributeOf('element', 'data-size').should.equal('default')
    await harness.tagNameOf('control').should.equal('select')
    await harness.classesOf('control').should.include('jn-native-select')
    await harness.attributeOf('control', 'data-slot').should.equal('native-select')
    await harness.attributeOf('control', 'data-size').should.equal('default')
    // attributes go on the select
    await harness.attributeOf('control', 'aria-label').should.equal('Status')
    await harness.classesOf('icon').should.include('jn-native-select-icon')
    await harness.classesOf('icon').should.include('jn-size-own')
    await harness.attributeOf('icon', 'data-slot').should.equal('native-select-icon')
    await harness.attributeOf('icon', 'aria-hidden').should.equal('true')
    // lucide's chevron-down
    await harness.classesOf('icon').should.include('lucide')
    const option = harness.control.options[1]!
    await harness.classesOf(option).should.include('jn-native-select-option')
    await harness.attributeOf(option, 'data-slot').should.equal('native-select-option')
    await harness.attributeOf(option, 'value').should.equal('todo')
    await harness.attributeOf(option, 'data-test-jn-value').should.equal('todo')
    await harness.read('options').should.eql(['', 'todo', 'done'])
    await harness.read('optionTexts').should.eql(['Select status', 'Todo', 'Done'])
    // the first option, as a native select
    await harness.read('value').should.equal('')
    await harness.read('selectedText').should.equal('Select status')
    await harness.read('size').should.equal('default')
    await harness.read('label').should.equal('Status')
    await a11yAudit()
  })

  test('its style sheet sizes it, and draws the chevron at its end', async function () {
    await render(
      <template>
        <NativeSelect @name="default" aria-label="Default" as |s|>
          <s.Option @value="a">A fairly long option</s.Option>
        </NativeSelect>
        <NativeSelect @name="sm" @size="sm" aria-label="Small" as |s|>
          <s.Option @value="a">A</s.Option>
        </NativeSelect>
        <NativeSelect @name="invalid" aria-label="Invalid" aria-invalid="true" as |s|>
          <s.Option @value="a">A</s.Option>
        </NativeSelect>
      </template>,
    )
    const harness = new NativeSelectHarness('default')
    // h-8, border included
    await harness.styleOf('control', 'height').should.equal('32px')
    // appearance-none: the browser's arrow is gone
    await harness.styleOf('control', 'appearance').should.equal('none')
    await harness.styleOf('control', 'border-top-width').should.equal('1px')
    // rounded-lg
    await harness.styleOf('control', 'border-top-left-radius').should.equal('10px')
    // ps-2.5
    await harness.styleOf('control', 'padding-left').should.equal('10px')
    // pe-8: room for the chevron
    await harness.styleOf('control', 'padding-right').should.equal('32px')
    // text-sm
    await harness.styleOf('control', 'font-size').should.equal('14px')
    // bg-transparent
    await harness.styleOf('control', 'background-color').should.equal('rgba(0, 0, 0, 0)')

    await harness.styleOf('element', 'position').should.equal('relative')
    const width = await harness.styleOf('element', 'width')
    // w-full in a w-fit wrapper
    await harness.styleOf('control', 'width').should.equal(width)
    // which fits it
    await the(px(width)).should.be.below(px(getComputedStyle(document.body).width))

    await harness.styleOf('icon', 'position').should.equal('absolute')
    // size-4
    await harness.styleOf('icon', 'width').should.equal('16px')
    // a click on it reaches the select
    await harness.styleOf('icon', 'pointer-events').should.equal('none')
    // end-2.5: at the end, on the right
    await harness.styleOf('icon', 'right').should.equal('10px')
    const box = await harness.boxOf()
    const chevron = await harness.boxOf('icon')
    // centred: top-1/2 -translate-y-1/2
    await the(Math.round(chevron.top + chevron.height / 2)).should.equal(
      Math.round(box.top + box.height / 2),
    )

    const small = new NativeSelectHarness('sm')
    await small.read('size').should.equal('sm')
    await small.attributeOf('control', 'data-size').should.equal('sm')
    // data-[size=sm]:h-7
    await small.styleOf('control', 'height').should.equal('28px')

    const invalid = new NativeSelectHarness('invalid')
    // aria-invalid: its border
    await invalid
      .styleOf('control', 'border-top-color')
      .should.not.equal(await harness.styleOf('control', 'border-top-color'))
    // and a ring
    await invalid.styleOf('control', 'box-shadow').should.not.equal('none')
    await a11yAudit()
  })

  test('groups, disabled options, and a disabled select', async function (assert) {
    await render(
      <template>
        <NativeSelect @name="department" aria-label="Department" as |s|>
          <s.Option @value="">Select department</s.Option>
          <s.OptGroup label="Engineering">
            <s.Option @value="frontend">Frontend</s.Option>
            <s.Option @value="backend" disabled>Backend</s.Option>
          </s.OptGroup>
          <s.OptGroup label="Sales" disabled>
            <s.Option @value="sales-rep">Sales Rep</s.Option>
          </s.OptGroup>
        </NativeSelect>
        <NativeSelect @name="off" aria-label="Off" disabled as |s|>
          <s.Option @value="">Disabled</s.Option>
        </NativeSelect>
      </template>,
    )
    const department = new NativeSelectParts('department')
    await department.read('groups').should.eql(['Engineering', 'Sales'])
    await department.read('optionsIn', 'Engineering').should.eql(['frontend', 'backend'])
    await department.classesOf('optgroup').should.include('jn-native-select-optgroup')
    await department.read('isOptionDisabled', 'frontend').should.be.false()
    await department.read('isOptionDisabled', 'backend').should.be.true()
    // its group is disabled
    await department.read('isOptionDisabled', 'sales-rep').should.be.true()

    const off = new NativeSelectHarness('off')
    await off.read('isDisabled').should.be.true()
    // has-[select:disabled]
    await off.styleOf('element', 'opacity').should.equal('0.5')
    await off.styleOf('control', 'cursor').should.equal('not-allowed')
    // a disabled select can’t be chosen from
    await assert.rejects(off.select(''))
    await a11yAudit()
  })

  test('uncontrolled from @defaultValue, or controlled with @value', async function () {
    class State {
      @tracked status = 'todo'
    }
    const state = new State()
    const heard: string[] = []
    const setStatus = (value: string) => {
      heard.push(value)
      state.status = value
    }
    await render(
      <template>
        <NativeSelect @name="own" @defaultValue="pear" aria-label="Fruit" as |s|>
          <s.Option @value="apple">Apple</s.Option>
          <s.Option @value="pear">Pear</s.Option>
        </NativeSelect>
        <NativeSelect
          @name="status"
          @value={{state.status}}
          @onValueChange={{setStatus}}
          aria-label="Status"
          as |s|
        >
          <s.Option @value="todo">Todo</s.Option>
          <s.Option @value="done">Done</s.Option>
        </NativeSelect>
      </template>,
    )
    const own = new NativeSelectHarness('own')
    // it starts from @defaultValue
    await own.read('value').should.equal('pear')
    await own.select('apple')
    await own.read('value').should.equal('apple')

    const status = new NativeSelectHarness('status')
    await status.read('value').should.equal('todo')
    await status.select('done')
    await the(heard).should.eql(['done'])
    await the(state.status).should.equal('done')
    state.status = 'todo'
    await settled()
    // it follows @value
    await status.read('value').should.equal('todo')
    await status.read('selectedText').should.equal('Todo')
    await a11yAudit()
  })

  test('keyboard: a native select in the tab order, with listeners of your own', async function () {
    let changes = 0
    const count = () => changes++
    await render(
      <template>
        <NativeSelect @name="first" aria-label="First" {{on "change" count}} as |s|>
          <s.Option @value="a">A</s.Option>
          <s.Option @value="b">B</s.Option>
        </NativeSelect>
        <NativeSelect @name="last" aria-label="Last" name="last" required class="mine" as |s|>
          <s.Option @value="a">A</s.Option>
        </NativeSelect>
      </template>,
    )
    const first = new NativeSelectHarness('first')
    // a native <select>: the browser's own keys open it and move through its options
    await the(first.control instanceof HTMLSelectElement).should.be.true()
    await first.focus()
    await first.read('isFocused').should.be.true()
    await first.select('b')
    // the caller’s listener runs
    await the(changes).should.equal(1)

    await tab()
    const last = new NativeSelectHarness('last')
    // Tab moves on to the next
    await last.read('isFocused').should.be.true()
    await last.attributeOf('control', 'name').should.equal('last')
    await last.classesOf('control').should.include('mine')
    await last.read('isRequired').should.be.true()
    await last.blur()
    await last.read('isFocused').should.be.false()
    await a11yAudit()
  })

  test('@icon replaces the chevron, and the parts work as modifiers', async function () {
    await render(
      <template>
        <NativeSelect @icon={{ChevronsUpDown}} aria-label="Sort" as |s|>
          <option value="new" {{s.option value="new"}}>Newest</option>
          <optgroup label="Other" {{s.optGroup}}>
            <option value="old" {{s.option value="old"}}>Oldest</option>
          </optgroup>
        </NativeSelect>
      </template>,
    )
    const harness = new NativeSelectParts()
    const icon = harness.find(IconHarness)
    await icon.read('isDecorative').should.be.true()
    await harness.classesOf('icon').should.include('jn-native-select-icon')
    // it isn't the chevron-down
    await the(harness.iconPath?.getAttribute('d') === 'm6 9 6 6 6-6').should.be.false()
    await harness.read('options').should.eql(['new', 'old'])
    // Not `option`: a local by an element's name turns the template's <option> into a call.
    const newest = harness.control.options[0]!
    await harness.classesOf(newest).should.include('jn-native-select-option')
    await harness.attributeOf(newest, 'data-test-jn-value').should.equal('new')
    await harness.read('groups').should.eql(['Other'])
    await harness.classesOf('optgroup').should.include('jn-native-select-optgroup')
    await a11yAudit()
  })

  test('RTL: the chevron and its room move to the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <NativeSelect @name="rtl" aria-label="الحالة" as |s|>
            <s.Option @value="">اختر الحالة</s.Option>
            <s.Option @value="todo">مهام</s.Option>
          </NativeSelect>
        </DirectionProvider>
      </template>,
    )
    const rtl = new NativeSelectHarness('rtl')
    await rtl.styleOf('control', 'direction').should.equal('rtl')
    // pe-8, at the end, on the left
    await rtl.styleOf('control', 'padding-left').should.equal('32px')
    await rtl.styleOf('control', 'padding-right').should.equal('10px')
    // end-2.5: at the end, on the left
    await rtl.styleOf('icon', 'left').should.equal('10px')
    await a11yAudit()
  })

  test('the harness reads its name, description and state through ARIA', async function (assert) {
    await render(
      <template>
        <label for="country">Country</label>
        <NativeSelect @name="country" id="country" aria-describedby="country-help" as |s|>
          <s.Option @value="us">United States</s.Option>
        </NativeSelect>
        <p id="country-help">Where you live.</p>
        <NativeSelect @name="invalid" aria-label="Invalid" aria-invalid="true" as |s|>
          <s.Option @value="">Error state</s.Option>
        </NativeSelect>
      </template>,
    )
    const country = new NativeSelectHarness('country')
    await country.read('label').should.equal('Country')
    await country.read('description').should.equal('Where you live.')
    await country.read('isInvalid').should.be.false()
    await new NativeSelectHarness('invalid').read('isInvalid').should.be.true()
    assert.throws(() => country.isOptionDisabled('mars'), /no option "mars"/)
    assert.throws(() => new NativeSelectHarness('missing').element, /no native-select "missing"/)
    await a11yAudit()
  })
})

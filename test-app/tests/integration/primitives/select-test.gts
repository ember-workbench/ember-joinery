import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { render, rerender, settled, waitUntil } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Select } from '@ember-joinery/primitives/select'
import { SelectHarness, pressKey, setupAnchorFallback, tab, the } from '@ember-joinery/test-support'
import { SelectParts } from 'test-app/tests/helpers/harnesses/primitives/select'

/** Fixed sizes, so where the content goes can be measured. */
const Styles = <template>
  <style>
    .sel-stage {
      position: fixed;
      top: 240px;
      left: 300px;
    }
    .sel-trigger {
      display: flex;
      width: 160px;
      height: 32px;
      padding: 0 8px;
      border: 0;
    }
    .sel-content {
      background: white;
      padding: 4px;
    }
    .sel-item {
      height: 30px;
      padding: 0 8px;
      display: flex;
      align-items: center;
    }
    .sel-viewport {
      padding: 0;
    }
  </style>
</template>

const fruits = [
  { value: 'apple', label: 'Apple' },
  { value: 'banana', label: 'Banana' },
  { value: 'blueberry', label: 'Blueberry' },
  { value: 'grapes', label: 'Grapes' },
  { value: 'pineapple', label: 'Pineapple' },
]

class State {
  @tracked value = 'banana'
  @tracked open = false
  values: string[] = []
  opens: boolean[] = []
  setValue = (value: string) => {
    this.values.push(value)
    this.value = value
  }
  setOpen = (open: boolean) => {
    this.opens.push(open)
    this.open = open
  }
}

const isGrapes = (value: string) => value === 'grapes'

const rect = (element: Element) => element.getBoundingClientRect()

/** Checks that `actual` is within 1px of `expected`. */
async function near(actual: number, expected: number): Promise<void> {
  await the(Math.abs(actual - expected)).should.not.be.above(1)
}

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | primitives | select', function (hooks) {
  setupRenderingTest(hooks)

  test('the trigger is a combobox that shows the placeholder, and the options render off the page while closed', async function () {
    await render(
      <template>
        <Select @name="fruit" as |s|>
          <s.Trigger aria-label="Fruit">
            <s.Value @placeholder="Select a fruit" />
            <s.Icon />
          </s.Trigger>
          <s.Content>
            <s.Viewport>
              {{#each fruits as |fruit|}}
                <s.Item @value={{fruit.value}} as |item|>
                  <item.ItemText>{{fruit.label}}</item.ItemText>
                </s.Item>
              {{/each}}
            </s.Viewport>
          </s.Content>
        </Select>
      </template>,
    )
    const select = new SelectHarness('fruit')
    await select.tagNameOf('trigger').should.equal('button')
    await select.attributeOf('trigger', 'type').should.equal('button')
    await select.attributeOf('trigger', 'role').should.equal('combobox')
    await select.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await select.attributeOf('trigger', 'aria-autocomplete').should.equal('none')
    await select.attributeOf('trigger', 'data-state').should.equal('closed')
    await select.attributeOf('trigger', 'data-placeholder').should.equal('')
    // nothing to control while closed
    await select.attributeOf('trigger', 'aria-controls').should.be.null()
    await select.read('valueText').should.equal('Select a fruit')
    await select.read('isPlaceholder').should.be.true()
    await select.read('value').should.equal('')
    await select.read('label').should.equal('Fruit')
    await select.textOf(select.part('icon')).should.equal('▼')
    await select.attributeOf(select.part('icon'), 'aria-hidden').should.equal('true')
    // no listbox in the page while closed
    await select.read('content').should.be.null()
    // no native select outside a form
    await select.read('nativeSelect').should.be.null()
    await a11yAudit()
  })

  test('uncontrolled: a press opens it, a press on an option chooses it, and focus goes back', async function () {
    await render(
      <template>
        <Select @defaultValue="banana" as |s|>
          <s.Trigger aria-label="Fruit"><s.Value @placeholder="Select a fruit" /></s.Trigger>
          <s.Content>
            <s.Viewport>
              {{#each fruits as |fruit|}}
                <s.Item @value={{fruit.value}} as |item|>
                  <item.ItemText>{{fruit.label}}</item.ItemText>
                  <item.ItemIndicator>✓</item.ItemIndicator>
                </s.Item>
              {{/each}}
            </s.Viewport>
          </s.Content>
        </Select>
      </template>,
    )
    const select = new SelectParts()
    // the chosen option’s text, while closed
    await select.read('valueText').should.equal('Banana')
    await select.read('isPlaceholder').should.be.false()

    await select.open()
    await select.read('isOpen').should.be.true()
    // in the top layer
    await select.read('isShown').should.be.true()
    await select.attributeOf('trigger', 'aria-controls').should.equal(select.content!.id)
    await select.attributeOf('content', 'role').should.equal('listbox')
    await select.attributeOf('content', 'data-state').should.equal('open')
    // named by its trigger
    await select.read('contentLabel').should.equal('Fruit')
    await select.read('options').should.eql(['apple', 'banana', 'blueberry', 'grapes', 'pineapple'])
    await select.read('isOptionSelected', 'banana').should.be.true()
    // focus goes to the chosen option
    await select.isFocusedAt(select.option('banana')).should.be.true()
    await select.read('highlighted').should.equal('banana')
    await select.attributeOf(select.option('banana'), 'aria-selected').should.equal('true')
    await select.textOf(select.indicatorOf('banana')).should.equal('✓')
    await select.locate(select.indicatorOf('apple')).should.be.absent()
    await select
      .attributeOf(select.option('apple'), 'aria-labelledby')
      .should.equal(select.optionTextOf('apple')!.id)
    await a11yAudit()

    await select.pressOption('grapes')
    await select.read('isOpen').should.be.false()
    await select.read('value').should.equal('grapes')
    await select.read('valueText').should.equal('Grapes')
    // focus is back on the trigger
    await select.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('controlled: @value and @onValueChange, @open and @onOpenChange', async function () {
    const state = new State()
    await render(
      <template>
        <Select
          @value={{state.value}}
          @onValueChange={{state.setValue}}
          @open={{state.open}}
          @onOpenChange={{state.setOpen}}
          as |s|
        >
          <s.Trigger aria-label="Fruit"><s.Value /></s.Trigger>
          <s.Content>
            <s.Viewport>
              {{#each fruits as |fruit|}}
                <s.Item @value={{fruit.value}} as |item|>
                  <item.ItemText>{{fruit.label}}</item.ItemText>
                </s.Item>
              {{/each}}
            </s.Viewport>
          </s.Content>
        </Select>
      </template>,
    )
    const select = new SelectHarness()
    await select.read('valueText').should.equal('Banana')
    await select.open()
    await the(state.opens).should.eql([true])
    await select.read('isOpen').should.be.true()
    await select.pressOption('apple')
    await the(state.values).should.eql(['apple'])
    await the(state.opens).should.eql([true, false])
    await select.read('valueText').should.equal('Apple')

    state.value = 'pineapple'
    await settled()
    // it shows the value it is given
    await select.read('valueText').should.equal('Pineapple')
    state.open = true
    await settled()
    // and opens when told
    await select.read('isOpen').should.be.true()
    await select.isFocusedAt(select.option('pineapple')).should.be.true()
    await a11yAudit()
    state.open = false
    await settled()
  })

  test('keyboard: Enter, Space and the arrows open it; arrows, Home and End move; Enter chooses; Escape closes', async function () {
    await render(
      <template>
        <Select as |s|>
          <s.Trigger aria-label="Fruit"><s.Value @placeholder="Pick" /></s.Trigger>
          <s.Content>
            <s.Viewport>
              {{#each fruits as |fruit|}}
                <s.Item @value={{fruit.value}} @disabled={{isGrapes fruit.value}} as |item|>
                  <item.ItemText>{{fruit.label}}</item.ItemText>
                </s.Item>
              {{/each}}
            </s.Viewport>
          </s.Content>
        </Select>
      </template>,
    )
    const select = new SelectHarness()
    for (const key of ['Enter', ' ', 'ArrowDown', 'ArrowUp'] as const) {
      await select.openWithKeyboard(key)
      // each key opens it
      await select.read('isOpen').should.be.true()
      // with nothing chosen, the first option
      await select.isFocusedAt(select.option('apple')).should.be.true()
      await select.pressEscape()
      await select.read('isOpen').should.be.false()
      // Escape returns focus to the trigger
      await select.read('isFocused').should.be.true()
    }

    await select.openWithKeyboard()
    await pressKey('ArrowDown')
    await select.isFocusedAt(select.option('banana')).should.be.true()
    await pressKey('ArrowDown')
    await pressKey('ArrowDown')
    // skipping the disabled option
    await select.isFocusedAt(select.option('pineapple')).should.be.true()
    await select.read('isOptionDisabled', 'grapes').should.be.true()
    await select.attributeOf(select.option('grapes'), 'data-disabled').should.equal('')
    await pressKey('ArrowDown')
    // no wrapping
    await select.isFocusedAt(select.option('pineapple')).should.be.true()
    await pressKey('Home')
    await select.isFocusedAt(select.option('apple')).should.be.true()
    await pressKey('End')
    await select.isFocusedAt(select.option('pineapple')).should.be.true()
    await pressKey('ArrowUp')
    await select.isFocusedAt(select.option('blueberry')).should.be.true()
    // Tab does nothing inside it
    await the(await pressKey('Tab')).should.be.true()
    await select.read('isOpen').should.be.true()
    await pressKey('Enter')
    await select.read('isOpen').should.be.false()
    await select.read('value').should.equal('blueberry')
    await select.read('isFocused').should.be.true()

    await pressKey(' ')
    // it opens on the chosen option
    await select.isFocusedAt(select.option('blueberry')).should.be.true()
    await pressKey(' ')
    // Space chooses too
    await select.read('value').should.equal('blueberry')
    await select.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('typeahead: on the closed trigger it chooses, in the open list it moves focus', async function () {
    await render(
      <template>
        <Select as |s|>
          <s.Trigger aria-label="Fruit"><s.Value @placeholder="Pick" /></s.Trigger>
          <s.Content>
            <s.Viewport>
              {{#each fruits as |fruit|}}
                <s.Item @value={{fruit.value}} as |item|>
                  <item.ItemText>{{fruit.label}}</item.ItemText>
                </s.Item>
              {{/each}}
            </s.Viewport>
          </s.Content>
        </Select>
      </template>,
    )
    const select = new SelectHarness()
    await select.focus()
    await select.typeahead('b')
    // it stays closed
    await select.read('isOpen').should.be.false()
    // "b" chooses Banana
    await select.read('value').should.equal('banana')
    await select.typeahead('b')
    // "b" again moves on
    await select.read('value').should.equal('blueberry')
    await new Promise(resolve => setTimeout(resolve, 1050))

    await select.openWithKeyboard()
    await select.isFocusedAt(select.option('blueberry')).should.be.true()
    await select.typeahead('pi')
    await select.isFocusedAt(select.option('pineapple')).should.be.true()
    await select.read('isOpen').should.be.true()
    await select.typeahead(' ')
    // Space while typing is part of the search
    await select.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('a disabled select doesn’t open, and a disabled option can’t be chosen', async function () {
    await render(
      <template>
        <Select @disabled={{true}} @name="off" as |s|>
          <s.Trigger aria-label="Fruit"><s.Value @placeholder="Pick" /></s.Trigger>
          <s.Content><s.Viewport>
              <s.Item @value="apple" as |item|><item.ItemText>Apple</item.ItemText></s.Item>
            </s.Viewport></s.Content>
        </Select>
        <Select @name="on" as |s|>
          <s.Trigger aria-label="Fruit"><s.Value @placeholder="Pick" /></s.Trigger>
          <s.Content><s.Viewport>
              <s.Item @value="apple" @disabled={{true}} as |item|>
                <item.ItemText>Apple</item.ItemText>
              </s.Item>
              <s.Item @value="banana" as |item|><item.ItemText>Banana</item.ItemText></s.Item>
            </s.Viewport></s.Content>
        </Select>
      </template>,
    )
    const off = new SelectHarness('off')
    await off.read('isDisabled').should.be.true()
    await the((off.trigger as HTMLButtonElement).disabled).should.be.true()
    await off.read('isOpen').should.be.false()

    const on = new SelectHarness('on')
    await on.open()
    // the first option that isn’t disabled
    await on.isFocusedAt(on.option('banana')).should.be.true()
    await on.pressOption('apple')
    // a press on a disabled option does nothing
    await on.read('isOpen').should.be.true()
    await on.read('value').should.equal('')
    await a11yAudit()
    await on.close()
  })

  test('groups are named by their labels, and separators are hidden from assistive technology', async function () {
    await render(
      <template>
        <Select as |s|>
          <s.Trigger aria-label="Food"><s.Value @placeholder="Pick" /></s.Trigger>
          <s.Content>
            <s.Viewport>
              <s.Group>
                <s.Label>Fruits</s.Label>
                <s.Item @value="apple" as |item|><item.ItemText>Apple</item.ItemText></s.Item>
              </s.Group>
              <s.Separator />
              <s.Group>
                <s.Label>Vegetables</s.Label>
                <s.Item @value="carrot" as |item|><item.ItemText>Carrot</item.ItemText></s.Item>
                <s.Item @value="leek" as |item|><item.ItemText>Leek</item.ItemText></s.Item>
              </s.Group>
            </s.Viewport>
          </s.Content>
        </Select>
      </template>,
    )
    const select = new SelectHarness()
    await select.open()
    await select.read('groups').should.eql(['Fruits', 'Vegetables'])
    await select.read('optionsIn', 'Vegetables').should.eql(['carrot', 'leek'])
    await select.attributeOf(select.part('group'), 'role').should.equal('group')
    await select.attributeOf(select.part('separator'), 'aria-hidden').should.equal('true')
    await a11yAudit()
  })

  test('item-aligned: the chosen option’s text sits over the value, and the content is as wide as the trigger', async function () {
    await render(
      <template>
        <Styles />
        <div class="sel-stage">
          <Select @defaultValue="blueberry" as |s|>
            <s.Trigger class="sel-trigger" aria-label="Fruit">
              <s.Value @placeholder="Pick" />
            </s.Trigger>
            <s.Content class="sel-content">
              <s.Viewport class="sel-viewport">
                {{#each fruits as |fruit|}}
                  <s.Item class="sel-item" @value={{fruit.value}} as |item|>
                    <item.ItemText>{{fruit.label}}</item.ItemText>
                  </s.Item>
                {{/each}}
              </s.Viewport>
            </s.Content>
          </Select>
        </div>
      </template>,
    )
    const select = new SelectParts()
    await select.open()
    await select.read('position').should.equal('item-aligned')
    const value = rect(select.queryPart('value')!)
    const text = await select.boxOf(select.optionTextOf('blueberry'))
    // the option’s text starts where the value does
    await near(text.left, value.left)
    // and sits on the same line
    await near(text.top + text.height / 2, value.top + value.height / 2)
    // at least as wide as the trigger
    await the(rect(select.content!).width).should.not.be.below(rect(select.trigger).width - 1)
    await a11yAudit()
  })

  test('item-aligned, right to left: the text lines up at the right', async function () {
    await render(
      <template>
        <Styles />
        <div class="sel-stage">
          <DirectionProvider @dir="rtl">
            <Select @defaultValue="banana" as |s|>
              <s.Trigger class="sel-trigger" aria-label="فاكهة"><s.Value /></s.Trigger>
              <s.Content class="sel-content">
                <s.Viewport>
                  <s.Item class="sel-item" @value="apple" as |item|>
                    <item.ItemText>تفاح</item.ItemText>
                  </s.Item>
                  <s.Item class="sel-item" @value="banana" as |item|>
                    <item.ItemText>موز</item.ItemText>
                  </s.Item>
                </s.Viewport>
              </s.Content>
            </Select>
          </DirectionProvider>
        </div>
      </template>,
    )
    const select = new SelectParts()
    await select.open()
    const value = rect(select.queryPart('value')!)
    const text = await select.boxOf(select.optionTextOf('banana'))
    // the option’s text ends where the value does
    await near(text.right, value.right)
    await pressKey('ArrowUp')
    // the arrows stay vertical
    await select.isFocusedAt(select.option('apple')).should.be.true()
    await a11yAudit()
  })

  test('scroll buttons show while the options can scroll, and a pointer over one scrolls', async function () {
    await render(
      <template>
        <Styles />
        <div style="position: fixed; top: 20px; left: 20px">
          <Select as |s|>
            <s.Trigger class="sel-trigger" aria-label="Number"><s.Value
                @placeholder="Pick"
              /></s.Trigger>
            <s.Content class="sel-content" @position="popper" style="max-height: 120px">
              <s.ScrollUpButton>▲</s.ScrollUpButton>
              <s.Viewport>
                {{#each fruits as |fruit|}}
                  <s.Item class="sel-item" @value={{fruit.value}} as |item|>
                    <item.ItemText>{{fruit.label}}</item.ItemText>
                  </s.Item>
                {{/each}}
              </s.Viewport>
              <s.ScrollDownButton>▼</s.ScrollDownButton>
            </s.Content>
          </Select>
        </div>
      </template>,
    )
    const select = new SelectParts()
    await select.open()
    // at the top, nothing above
    await select.read('canScrollUp').should.be.false()
    // more below
    await select.read('canScrollDown').should.be.true()
    const down = select.part('scroll-down-button')
    await select.attributeOf(down, 'aria-hidden').should.equal('true')
    await select.textOf(down).should.equal('▼')
    const viewport = select.part('viewport')
    await select.pointerOnScrollDown(true)
    await waitUntil(() => viewport.scrollTop > 0, { timeout: 2000 })
    await select.pointerOnScrollDown(false)
    // it scrolled
    await the(viewport.scrollTop).should.be.above(0)
    // The viewport's scroll event comes a frame later, which `settled()` doesn't wait for: the
    // buttons follow a scroll the select makes itself as it makes it.
    // and now there is something above
    await select.read('canScrollUp').should.be.true()
    await pressKey('End')
    await select.isFocusedAt(select.option('pineapple')).should.be.true()
    // at the bottom, nothing below
    await select.read('canScrollDown').should.be.false()
    await pressKey('Home')
    await select.isFocusedAt(select.option('apple')).should.be.true()
    // back at the top, nothing above
    await select.read('canScrollUp').should.be.false()
    // and more below again
    await select.read('canScrollDown').should.be.true()
    await a11yAudit()
  })

  test('typeahead in a scrolling list: the scroll buttons follow at once, before the scroll event', async function () {
    // The viewport's scroll event can come late. Hold it back, so only the select itself can
    // tell the buttons that its typeahead scrolled the list.
    const holdBack = (event: Event) => event.stopImmediatePropagation()
    window.addEventListener('scroll', holdBack, { capture: true })
    try {
      await render(
        <template>
          <Styles />
          <div style="position: fixed; top: 20px; left: 20px">
            <Select as |s|>
              <s.Trigger class="sel-trigger" aria-label="Number"><s.Value
                  @placeholder="Pick"
                /></s.Trigger>
              <s.Content class="sel-content" @position="popper" style="max-height: 120px">
                <s.ScrollUpButton>▲</s.ScrollUpButton>
                <s.Viewport>
                  {{#each fruits as |fruit|}}
                    <s.Item class="sel-item" @value={{fruit.value}} as |item|>
                      <item.ItemText>{{fruit.label}}</item.ItemText>
                    </s.Item>
                  {{/each}}
                </s.Viewport>
                <s.ScrollDownButton>▼</s.ScrollDownButton>
              </s.Content>
            </Select>
          </div>
        </template>,
      )
      const select = new SelectParts()
      await select.open()
      await select.read('canScrollUp').should.be.false()
      await select.read('canScrollDown').should.be.true()
      await select.typeahead('p')
      await select.isFocusedAt(select.option('pineapple')).should.be.true()
      // the last option is in view: more above, nothing below
      await select.read('canScrollUp').should.be.true()
      await select.read('canScrollDown').should.be.false()
      await a11yAudit()
    } finally {
      window.removeEventListener('scroll', holdBack, { capture: true })
    }
  })

  test('a press outside closes it; window blur closes it', async function () {
    await render(
      <template>
        <Select as |s|>
          <s.Trigger aria-label="Fruit"><s.Value @placeholder="Pick" /></s.Trigger>
          <s.Content><s.Viewport>
              <s.Item @value="apple" as |item|><item.ItemText>Apple</item.ItemText></s.Item>
            </s.Viewport></s.Content>
        </Select>
      </template>,
    )
    const select = new SelectHarness()
    await select.open()
    // the rest of the page is inert
    await select.attributeOf('trigger', 'inert').should.equal('')
    await select.pressOutside()
    await select.read('isOpen').should.be.false()
    await select.attributeOf('trigger', 'inert').should.be.null()
    await select.open()
    window.dispatchEvent(new Event('blur'))
    await settled()
    await select.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('in a form, a hidden native select carries the value under @formName and tells the form', async function () {
    const changes: string[] = []
    const onChange = (event: Event) => changes.push((event.target as HTMLSelectElement).value)
    await render(
      <template>
        {{! Named form element, not form: a local named form would turn <form> into a call to it. }}
        <form id="order" data-test-order {{on "change" onChange}}>
          <Select @formName="fruit" @required={{true}} @defaultValue="apple" as |s|>
            <s.Trigger aria-label="Fruit"><s.Value /></s.Trigger>
            <s.Content><s.Viewport>
                {{#each fruits as |fruit|}}
                  <s.Item @value={{fruit.value}} as |item|>
                    <item.ItemText>{{fruit.label}}</item.ItemText>
                  </s.Item>
                {{/each}}
              </s.Viewport></s.Content>
          </Select>
        </form>
      </template>,
    )
    const select = new SelectHarness()
    await rerender()
    const native = select.nativeSelect!
    await select.attributeOf(native, 'name').should.equal('fruit')
    await select.attributeOf(native, 'aria-hidden').should.equal('true')
    await select.attributeOf(native, 'tabindex').should.equal('-1')
    await the(native.required).should.be.true()
    await the(native.value).should.equal('apple')
    // aria-required on the trigger
    await select.read('isRequired').should.be.true()
    await the([...native.options].map(option => option.value)).should.eql(
      fruits.map(fruit => fruit.value),
    )
    // the form data has it
    await the(new FormData(fixture('order').element as HTMLFormElement).get('fruit')).should.equal(
      'apple',
    )
    await select.select('pineapple')
    await settled()
    await the(native.value).should.equal('pineapple')
    // a change event bubbled to the form
    await the(changes).should.eql(['pineapple'])
    await a11yAudit()
  })

  test('Tab leaves the closed select, and the open one keeps focus inside', async function () {
    await render(
      <template>
        <button type="button" id="before" data-test-before>Before</button>
        <Select as |s|>
          <s.Trigger aria-label="Fruit"><s.Value @placeholder="Pick" /></s.Trigger>
          <s.Content><s.Viewport>
              <s.Item @value="apple" as |item|><item.ItemText>Apple</item.ItemText></s.Item>
            </s.Viewport></s.Content>
        </Select>
        <button type="button" id="after" data-test-after>After</button>
      </template>,
    )
    const select = new SelectHarness()
    await fixture('before').locate().focus()
    await tab()
    // the trigger is in the tab order
    await select.read('isFocused').should.be.true()
    await tab()
    await fixture('after').isFocusedAt().should.be.true()
    await a11yAudit()
  })
})

module('Integration | primitives | select (Floating UI)', function (hooks) {
  setupRenderingTest(hooks)
  setupAnchorFallback(hooks)

  test('popper: below the trigger, at its start, with Radix’s custom properties', async function () {
    await render(
      <template>
        <Styles />
        <div class="sel-stage">
          <Select as |s|>
            <s.Trigger class="sel-trigger" aria-label="Fruit"><s.Value
                @placeholder="Pick"
              /></s.Trigger>
            <s.Content class="sel-content" @position="popper" @sideOffset={{4}}>
              <s.Viewport>
                <s.Item class="sel-item" @value="apple" as |item|>
                  <item.ItemText>Apple</item.ItemText>
                </s.Item>
              </s.Viewport>
            </s.Content>
          </Select>
        </div>
      </template>,
    )
    const select = new SelectHarness()
    await select.open()
    await select.read('position').should.equal('popper')
    const t = rect(select.trigger)
    const c = rect(select.content!)
    // below, 4px off
    await near(c.top, t.bottom + 4)
    // at the start
    await near(c.left, t.left)
    await select.read('side').should.equal('bottom')
    await the(select.content!.style.getPropertyValue('--radix-select-trigger-width')).should.equal(
      'var(--jn-anchor-width)',
    )
    // as wide as the trigger
    await select.styleOf('content', '--jn-anchor-width').should.equal(`${t.width}px`)
    await a11yAudit()
  })
})

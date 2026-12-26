import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { array, get } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Combobox } from '@ember-joinery/primitives/combobox'
import { ComboboxHarness, hover, pressKey, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { Combo } from 'test-app/tests/helpers/harnesses/primitives/combobox'

const frameworks = ['Next.js', 'SvelteKit', 'Nuxt.js', 'Remix', 'Astro']

const timezones = [
  { value: 'Americas', items: ['(GMT-5) New York', '(GMT-8) Los Angeles'] },
  { value: 'Europe', items: ['(GMT+0) London', '(GMT+1) Paris'] },
]

const isFirst = (index: number) => index === 0

class State {
  @tracked value: unknown = null
  @tracked inputValue = ''
  values: unknown[] = []
  inputs: string[] = []
  setValue = (value: unknown) => {
    this.values.push(value)
    this.value = value
  }
  setInputValue = (value: string) => {
    this.inputs.push(value)
    this.inputValue = value
  }
}

module('Integration | primitives | combobox', function (hooks) {
  setupRenderingTest(hooks)

  test('the input is a combobox for a listbox, and the list renders only while open', async function () {
    await render(
      <template>
        <Combobox @name="framework" @items={{frameworks}} as |c|>
          <c.Input placeholder="Select a framework" />
          <c.Content>
            <c.Empty>No items found.</c.Empty>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness('framework')
    await combobox.attributeOf('input', 'role').should.equal('combobox')
    await combobox.attributeOf('input', 'aria-expanded').should.equal('false')
    await combobox.attributeOf('input', 'aria-haspopup').should.equal('listbox')
    await combobox.attributeOf('input', 'aria-autocomplete').should.equal('list')
    await combobox.attributeOf('input', 'autocomplete').should.equal('off')
    await combobox.attributeOf('input', 'aria-controls').should.be.null()
    // named by its placeholder
    await combobox.read('label').should.equal('Select a framework')
    await combobox.read('content').should.be.null()

    await combobox.open()
    await combobox.read('isOpen').should.be.true()
    // in the top layer
    await combobox.read('isShown').should.be.true()
    await combobox.attributeOf('input', 'aria-controls').should.equal(combobox.list!.id)
    await combobox.attributeOf('list', 'role').should.equal('listbox')
    await combobox.attributeOf('content', 'data-open').should.equal('')
    await combobox.attributeOf('content', 'role').should.equal('presentation')
    await combobox.read('items').should.eql(frameworks)
    // a press opens it with nothing highlighted
    await combobox.read('highlighted').should.be.null()
    // focus stays in the input
    await combobox.isFocusedAt('input').should.be.true()
    // Empty says nothing while there are items
    await combobox.read('emptyText').should.equal('')
    await a11yAudit()
  })

  test('typing filters the items, ignoring case and accents, and Empty speaks when nothing matches', async function () {
    await render(
      <template>
        <Combobox @items={{frameworks}} as |c|>
          <c.Input placeholder="Select a framework" />
          <c.Content>
            <c.Empty>No items found.</c.Empty>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.type('nu')
    // typing opens it
    await combobox.read('isOpen').should.be.true()
    await combobox.read('items').should.eql(['Nuxt.js'])
    await combobox.deleteBackward(2)
    // an empty query shows everything
    await combobox.read('items').should.eql(frameworks)
    await combobox.type('ÁSTRO')
    // case and accents are ignored
    await combobox.read('items').should.eql(['Astro'])
    await combobox.type('x')
    await combobox.read('items').should.eql([])
    await combobox.read('isEmpty').should.be.true()
    await combobox.attributeOf('content', 'data-empty').should.equal('')
    await combobox.read('emptyText').should.equal('No items found.')
    await combobox.attributeOf(combobox.queryPart('empty'), 'role').should.equal('status')
    await a11yAudit()
  })

  test('keyboard: the arrows open and move the highlight round, Enter chooses, Escape closes and then clears', async function () {
    await render(
      <template>
        <Combobox @items={{frameworks}} as |c|>
          <c.Input placeholder="Select a framework" />
          <c.Content>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.focus()
    await pressKey('ArrowDown')
    // ArrowDown opens it
    await combobox.read('isOpen').should.be.true()
    // on the first item
    await combobox.read('highlighted').should.equal('Next.js')
    await combobox.attributeOf(combobox.item('Next.js'), 'data-highlighted').should.equal('')
    await pressKey('ArrowDown')
    await combobox.read('highlighted').should.equal('SvelteKit')
    await pressKey('ArrowUp')
    await pressKey('ArrowUp')
    // up from the first: back to the input
    await combobox.read('highlighted').should.be.null()
    await pressKey('ArrowUp')
    // and round to the last
    await combobox.read('highlighted').should.equal('Astro')
    await pressKey('ArrowDown')
    // down from the last: back to the input
    await combobox.read('highlighted').should.be.null()
    await pressKey('ArrowDown')
    await combobox.read('highlighted').should.equal('Next.js')
    await pressKey('ArrowDown')
    await pressKey('Enter')
    await combobox.read('isOpen').should.be.false()
    // the input shows the chosen label
    await combobox.read('inputValue').should.equal('SvelteKit')
    await combobox.isFocusedAt('input').should.be.true()

    await pressKey('ArrowDown')
    // reopened on the chosen item
    await combobox.read('highlighted').should.equal('SvelteKit')
    // its label doesn’t filter the list
    await combobox.read('items').should.eql(frameworks)
    await combobox.read('isItemSelected', 'SvelteKit').should.be.true()
    await combobox.pressEscape()
    // Escape closes it
    await combobox.read('isOpen').should.be.false()
    await combobox.read('inputValue').should.equal('SvelteKit')
    await combobox.pressEscape()
    // Escape on the closed list clears it
    await combobox.read('inputValue').should.equal('')
    await combobox.open()
    // and the value
    await combobox.read('isItemSelected', 'SvelteKit').should.be.false()
    await a11yAudit()
  })

  test('the pointer: hovering highlights, a press chooses, a press outside closes and puts the label back', async function () {
    await render(
      <template>
        <Combobox @items={{frameworks}} @defaultValue="Remix" as |c|>
          <c.Input placeholder="Select a framework" />
          <c.Content>
            <c.List as |item|>
              <c.Item @value={{item}} as |i|>{{item}}<i.ItemIndicator>✓</i.ItemIndicator></c.Item>
            </c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new Combo()
    // the input starts with the value’s label
    await combobox.read('inputValue').should.equal('Remix')
    await combobox.open()
    // opened on the chosen item
    await combobox.read('highlighted').should.equal('Remix')
    await combobox.textOf(combobox.indicatorOf('Remix')).should.equal('✓')
    await combobox.locate(combobox.indicatorOf('Astro')).should.be.absent()
    await hover(combobox.item('Astro'))
    await combobox.read('highlighted').should.equal('Astro')
    await combobox.pressItem('Astro')
    await combobox.read('isOpen').should.be.false()
    await combobox.read('inputValue').should.equal('Astro')

    await combobox.type('x')
    await combobox.read('inputValue').should.equal('Astrox')
    await combobox.pressOutside()
    await combobox.read('isOpen').should.be.false()
    // what was typed gives way to the value
    await combobox.read('inputValue').should.equal('Astro')
    await a11yAudit()
  })

  test('controlled: @value with @onValueChange, @inputValue with @onInputValueChange', async function () {
    const state = new State()
    state.value = 'Nuxt.js'
    state.inputValue = 'Nuxt.js'
    await render(
      <template>
        <Combobox
          @items={{frameworks}}
          @value={{state.value}}
          @onValueChange={{state.setValue}}
          @inputValue={{state.inputValue}}
          @onInputValueChange={{state.setInputValue}}
          as |c|
        >
          <c.Input placeholder="Select a framework" />
          <c.Content>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.type('?')
    await the(state.inputs).should.eql(['Nuxt.js?'])
    await combobox.deleteBackward()
    await combobox.deleteBackward(7)
    // emptying the input clears the value
    await the(state.values).should.eql([null])
    await combobox.type('re')
    await combobox.pressItem('Remix')
    await the(state.values).should.eql([null, 'Remix'])
    await the(state.inputValue).should.equal('Remix')
    state.value = 'Astro'
    state.inputValue = 'Astro'
    await settled()
    // it shows what it is given
    await combobox.read('inputValue').should.equal('Astro')
    await a11yAudit()
  })

  test('autoHighlight highlights the first match as you type', async function () {
    await render(
      <template>
        <Combobox @items={{frameworks}} @autoHighlight={{true}} as |c|>
          <c.Input placeholder="Select a framework" />
          <c.Content>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.type('s')
    await combobox.read('items').should.eql(['Next.js', 'SvelteKit', 'Nuxt.js', 'Astro'])
    await combobox.read('highlighted').should.equal('Next.js')
    await combobox.type('v')
    await combobox.read('highlighted').should.equal('SvelteKit')
    await pressKey('Enter')
    await combobox.read('inputValue').should.equal('SvelteKit')
    await a11yAudit()
  })

  test('multiple: chips for the chosen items, Backspace and the remove buttons take them off', async function () {
    await render(
      <template>
        <Combobox @items={{frameworks}} @multiple={{true}} @defaultValue={{array "Next.js"}} as |c|>
          <div {{c.chips}}>
            <c.Value as |values|>
              {{#each values as |value|}}
                <c.Chip @value={{value}} as |chip|>
                  {{value}}
                  <chip.Remove aria-label="Remove {{value}}">×</chip.Remove>
                </c.Chip>
              {{/each}}
              <c.Input aria-label="Frameworks" />
            </c.Value>
          </div>
          <c.Content @anchor={{c.chipsElement}}>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new Combo()
    await combobox.read('chips').should.eql(['Next.js'])
    await combobox.attributeOf('chipsElement', 'role').should.equal('toolbar')
    await combobox.open()
    await combobox.attributeOf('list', 'aria-multiselectable').should.equal('true')
    await combobox.pressItem('Remix')
    // it stays open to choose more
    await combobox.read('isOpen').should.be.true()
    await combobox.read('chips').should.eql(['Next.js', 'Remix'])
    await combobox.read('isItemSelected', 'Remix').should.be.true()
    await combobox.pressItem('Next.js')
    // choosing a chosen item takes it off
    await combobox.read('chips').should.eql(['Remix'])

    await combobox.type('as')
    await combobox.pressItem('Astro')
    // choosing while filtering closes it
    await combobox.read('isOpen').should.be.false()
    // and empties the input
    await combobox.read('inputValue').should.equal('')
    await combobox.read('chips').should.eql(['Remix', 'Astro'])

    await combobox.focus()
    await pressKey('Backspace')
    // Backspace in the empty input takes the last off
    await combobox.read('chips').should.eql(['Remix'])
    await combobox.removeChip('Remix')
    await combobox.read('chips').should.eql([])
    // focus goes back to the input
    await combobox.isFocusedAt('input').should.be.true()
    await a11yAudit()
  })

  test('chips: the start arrow moves into them, and Backspace on one removes it', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Combobox
            @items={{frameworks}}
            @multiple={{true}}
            @defaultValue={{array "Next.js" "Remix"}}
            as |c|
          >
            <div {{c.chips}}>
              <c.Value as |values|>
                {{#each values as |value|}}<c.Chip @value={{value}}>{{value}}</c.Chip>{{/each}}
              </c.Value>
              <c.Input aria-label="أطر العمل" />
            </div>
            <c.Content><c.List as |item|><c.Item
                  @value={{item}}
                >{{item}}</c.Item></c.List></c.Content>
          </Combobox>
        </DirectionProvider>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.focus()
    await pressKey('ArrowRight')
    // right to left, ArrowRight goes back to the last chip
    await combobox.isFocusedAt(combobox.chip('Remix')).should.be.true()
    await pressKey('ArrowRight')
    await settled()
    await combobox.isFocusedAt(combobox.chip('Next.js')).should.be.true()
    await pressKey('ArrowLeft')
    await settled()
    await combobox.isFocusedAt(combobox.chip('Remix')).should.be.true()
    await pressKey('Backspace')
    await combobox.read('chips').should.eql(['Next.js'])
    await settled()
    // focus moves to the chip before
    await combobox.isFocusedAt(combobox.chip('Next.js')).should.be.true()
    await pressKey('a')
    // typing goes back to the input
    await combobox.isFocusedAt('input').should.be.true()
    await a11yAudit()
  })

  test('groups: the filter keeps the groups that match, each named by its label', async function () {
    await render(
      <template>
        <Combobox @items={{timezones}} as |c|>
          <c.Input placeholder="Select a timezone" />
          <c.Content>
            <c.Empty>No timezones found.</c.Empty>
            <c.List as |group index|>
              <c.Group @items={{group.items}} as |g|>
                <c.GroupLabel>{{group.value}}</c.GroupLabel>
                <g.Collection as |item|><c.Item @value={{item}}>{{item}}</c.Item></g.Collection>
                {{! Inside the group, between groups, as upstream's example puts it. }}
                {{#if (isFirst index)}}<c.Separator />{{/if}}
              </c.Group>
            </c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new Combo()
    await combobox.open()
    await combobox.read('groups').should.eql(['Americas', 'Europe'])
    await combobox.read('items').should.have.length(4)
    await combobox.type('par')
    // a group with no match goes
    await combobox.read('groups').should.eql(['Europe'])
    await combobox.read('items').should.eql(['(GMT+1) Paris'])
    await combobox.attributeOf('separator', 'aria-hidden').should.equal('true')
    await a11yAudit()
  })

  test('the trigger and the clear button', async function () {
    await render(
      <template>
        <Combobox @items={{frameworks}} @defaultValue="Astro" as |c|>
          <c.Input placeholder="Select a framework" />
          <c.Trigger aria-label="Show frameworks">▼</c.Trigger>
          <c.Clear aria-label="Clear" />
          <c.Content><c.List as |item|><c.Item
                @value={{item}}
              >{{item}}</c.Item></c.List></c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.attributeOf('trigger', 'tabindex').should.equal('-1')
    await combobox.attributeOf('trigger', 'aria-haspopup').should.equal('listbox')
    await combobox.pressTrigger()
    await combobox.read('isOpen').should.be.true()
    await combobox.attributeOf('trigger', 'data-popup-open').should.equal('')
    await combobox.attributeOf('trigger', 'aria-expanded').should.equal('true')
    // focus goes to the input
    await combobox.isFocusedAt('input').should.be.true()
    await combobox.pressTrigger()
    // a second press closes it
    await combobox.read('isOpen').should.be.false()

    await combobox.textOf('clearButton').should.equal('x')
    await combobox.attributeOf('clearButton', 'tabindex').should.equal('-1')
    await combobox.clear()
    await combobox.read('inputValue').should.equal('')
    // nothing left to clear
    await combobox.read('clearButton').should.be.null()
    await combobox.isFocusedAt('input').should.be.true()
    await a11yAudit()
  })

  test('disabled: the input and its buttons don’t open it', async function () {
    await render(
      <template>
        <Combobox @items={{frameworks}} @disabled={{true}} as |c|>
          <c.Input placeholder="Select a framework" />
          <c.Trigger aria-label="Show frameworks">▼</c.Trigger>
          <c.Content><c.List as |item|><c.Item
                @value={{item}}
              >{{item}}</c.Item></c.List></c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.read('isDisabled').should.be.true()
    await the(combobox.input!.disabled).should.be.true()
    await the((combobox.trigger as HTMLButtonElement).disabled).should.be.true()
    await a11yAudit()
  })

  test('controlled: a close the parent refuses leaves it open and still filtering', async function () {
    const asked: boolean[] = []
    const refuse = (open: boolean) => void asked.push(open)
    await render(
      <template>
        <Combobox @items={{frameworks}} @open={{true}} @onOpenChange={{refuse}} as |c|>
          <c.Input placeholder="Select a framework" />
          <c.Content>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.type('n')
    await combobox.read('items').should.eql(['Next.js', 'Nuxt.js'])
    await combobox.pressEscape()
    // it asked to close
    await the(asked.at(-1)).should.be.false()
    // the parent kept it open
    await combobox.read('isOpen').should.be.true()
    await combobox.type('u')
    // the query is not frozen
    await combobox.read('items').should.eql(['Nuxt.js'])
    await a11yAudit()
  })

  test('reopened while it animates out, it filters by what is typed', async function () {
    await render(
      <template>
        <style>
          @keyframes test-combobox-exit {
            from {
              opacity: 1;
            }
            to {
              opacity: 0;
            }
          }
          [data-jn-combobox-popup][data-closed] {
            animation: test-combobox-exit 200ms;
          }
        </style>
        <Combobox @items={{frameworks}} as |c|>
          <c.Input placeholder="Select a framework" />
          <c.Content>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.type('n')
    const input = combobox.input!
    // Not through the harness, which waits for the exit animation to end.
    input.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }))
    await rerender()
    await combobox.read('isOpen').should.be.false()
    // still animating out
    await combobox.read('content').should.not.be.null()
    input.value += 'u'
    input.dispatchEvent(
      new InputEvent('input', { inputType: 'insertText', data: 'u', bubbles: true }),
    )
    await rerender()
    // typing opens it again
    await combobox.read('isOpen').should.be.true()
    // by the new query, not the frozen one
    await combobox.read('items').should.eql(['Nuxt.js'])
    await settled()
    await a11yAudit()
  })

  test('the input inside the popup: the trigger is the combobox, and focus goes in and back', async function () {
    const countries = [
      { value: '', label: 'Select country' },
      { value: 'ar', label: 'Argentina' },
      { value: 'au', label: 'Australia' },
      { value: 'br', label: 'Brazil' },
    ]
    await render(
      <template>
        <Combobox @items={{countries}} @defaultValue={{get countries 0}} as |c|>
          <button type="button" aria-label="Country" {{c.trigger}}><c.Value /></button>
          <c.Content>
            <c.Input placeholder="Search" />
            <c.List as |item|><c.Item @value={{item}}>{{get item "label"}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    const trigger = combobox.trigger!
    // the Value shows the chosen item’s label
    await combobox.textOf(trigger).should.equal('Select country')
    await combobox.attributeOf(trigger, 'role').should.equal('combobox')
    await combobox.attributeOf(trigger, 'aria-haspopup').should.equal('dialog')
    await combobox.attributeOf(trigger, 'tabindex').should.equal('0')
    await combobox.read('input').should.be.null()
    await combobox.pressTrigger()
    await combobox.read('isOpen').should.be.true()
    await combobox.attributeOf('content', 'role').should.equal('dialog')
    // focus goes to the input in the popup
    await combobox.isFocusedAt('input').should.be.true()
    // which starts empty, for a search
    await combobox.read('inputValue').should.equal('')
    await combobox.type('bra')
    await combobox.read('items').should.eql(['Brazil'])
    await pressKey('ArrowDown')
    await combobox.read('highlighted').should.equal('Brazil')
    await pressKey('Enter')
    await combobox.read('isOpen').should.be.false()
    await combobox.textOf(trigger).should.equal('Brazil')
    // focus goes back to the trigger
    await combobox.isFocusedAt(trigger).should.be.true()
    await combobox.pressTrigger()
    // the search starts empty again
    await combobox.read('inputValue').should.equal('')
    await combobox.pressEscape()
    await a11yAudit()
  })

  test('filtering elsewhere: @filter={{null}} shows @items as given, for results from a server', async function () {
    class Search {
      @tracked items: string[] = []
      queries: string[] = []
      search = (query: string) => {
        this.queries.push(query)
        // A server's answer, after a delay.
        void Promise.resolve().then(() => {
          this.items = frameworks.filter(name => name.toLowerCase().startsWith(query.toLowerCase()))
        })
      }
    }
    const search = new Search()
    await render(
      <template>
        <Combobox
          @items={{search.items}}
          @filter={{null}}
          @onInputValueChange={{search.search}}
          as |c|
        >
          <c.Input placeholder="Search frameworks" />
          <c.Content>
            <c.Empty>No results.</c.Empty>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.type('n')
    await settled()
    await the(search.queries).should.eql(['n'])
    // the server’s items, unfiltered
    await combobox.read('items').should.eql(['Next.js', 'Nuxt.js'])
    await combobox.type('e')
    await settled()
    await combobox.read('items').should.eql(['Next.js'])
    await combobox.pressItem('Next.js')
    await combobox.read('inputValue').should.equal('Next.js')
    await a11yAudit()
  })

  test('in a form, hidden inputs carry each value under @formName', async function () {
    await render(
      <template>
        <form id="stack" data-test-stack>
          <Combobox
            @items={{frameworks}}
            @multiple={{true}}
            @formName="frameworks"
            @defaultValue={{array "Remix" "Astro"}}
            as |c|
          >
            <c.Input aria-label="Frameworks" />
            <c.Content><c.List as |item|><c.Item
                  @value={{item}}
                >{{item}}</c.Item></c.List></c.Content>
          </Combobox>
        </form>
      </template>,
    )
    const combobox = new Combo()
    await combobox.read('formValues').should.eql(['Remix', 'Astro'])
    const data = new FormData(new FixtureHarness('stack').element as HTMLFormElement)
    await the(data.getAll('frameworks')).should.eql(['Remix', 'Astro'])
    await combobox.pressThenFocusInput()
    await a11yAudit()
  })

  /** Sends one key to an element. */
  async function key(element: Element, init: Record<string, unknown>): Promise<boolean> {
    const event = new KeyboardEvent('keydown', { bubbles: true, cancelable: true, ...init })
    element.dispatchEvent(event)
    await settled()
    return event.defaultPrevented
  }

  test('while an input method composes, its keys choose nothing', async function () {
    await render(
      <template>
        <Combobox @items={{frameworks}} @autoHighlight={{true}} as |c|>
          <c.Input placeholder="Select a framework" />
          <c.Content>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.type('s')
    const input = combobox.input!
    // Enter ends the composition; Safari sends it after the end, with the key code 229.
    await the(await key(input, { key: 'Enter', isComposing: true })).should.be.false()
    await the(await key(input, { key: 'Enter', keyCode: 229 })).should.be.false()
    await the(await key(input, { key: 'ArrowDown', isComposing: true })).should.be.false()
    await combobox.read('isOpen').should.be.true()
    await combobox.read('highlighted').should.equal('Next.js')
    await combobox.read('inputValue').should.equal('s')
    await key(input, { key: 'Enter' })
    await combobox.read('inputValue').should.equal('Next.js')
    await a11yAudit()
  })

  test('Backspace takes the last chip off when its value is a copy', async function () {
    const items = [{ id: 1 }, { id: 2 }]
    const isSame = (a: unknown, b: unknown) => (a as { id: number }).id === (b as { id: number }).id
    const toLabel = (item: unknown) => `Item ${(item as { id: number }).id}`
    const copy = (item: unknown) => ({ ...(item as { id: number }) })
    await render(
      <template>
        <Combobox
          @items={{items}}
          @multiple={{true}}
          @defaultValue={{items}}
          @isItemEqualToValue={{isSame}}
          @itemToStringLabel={{toLabel}}
          as |c|
        >
          <div {{c.chips}}>
            <c.Value as |values|>
              {{#each values as |item|}}
                <c.Chip @value={{copy item}}>{{toLabel item}}</c.Chip>
              {{/each}}
              <c.Input aria-label="Items" />
            </c.Value>
          </div>
        </Combobox>
      </template>,
    )
    const combobox = new Combo()
    await combobox.read('chips').should.eql(['Item 1', 'Item 2'])
    await combobox.focus()
    await pressKey('Backspace')
    await combobox.read('chips').should.eql(['Item 1'])
    await a11yAudit()
  })

  test('a shortcut on the closed trigger of a popup combobox chooses nothing', async function () {
    await render(
      <template>
        <Combobox @items={{frameworks}} as |c|>
          <button type="button" aria-label="Framework" {{c.trigger}}><c.Value /></button>
          <c.Content>
            <c.Input placeholder="Search" />
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    const trigger = combobox.trigger!
    for (const modifier of ['metaKey', 'altKey', 'ctrlKey']) {
      await key(trigger, { key: 'r', [modifier]: true })
      await combobox.textOf(trigger).should.equal('')
    }
    await key(trigger, { key: 'r' })
    await combobox.textOf(trigger).should.equal('Remix')
    await a11yAudit()
  })

  test('Backspace on a chip moves focus to the chip that takes its place', async function () {
    await render(
      <template>
        <Combobox
          @items={{frameworks}}
          @multiple={{true}}
          @defaultValue={{array "Next.js" "Remix" "Astro"}}
          as |c|
        >
          <div {{c.chips}}>
            <c.Value as |values|>
              {{#each values as |value|}}
                <c.Chip @value={{value}}>{{value}}</c.Chip>
              {{/each}}
              <c.Input aria-label="Frameworks" />
            </c.Value>
          </div>
        </Combobox>
      </template>,
    )
    const combobox = new Combo()
    const chip = (index: number) =>
      document.querySelectorAll<HTMLElement>('[data-test-jn-part="chip"]')[index]!
    chip(0).focus()
    await key(chip(0), { key: 'Backspace' })
    await combobox.read('chips').should.eql(['Remix', 'Astro'])
    await the(document.activeElement).should.equal(chip(0))
    await key(chip(0), { key: 'Delete' })
    await combobox.read('chips').should.eql(['Astro'])
    await the(document.activeElement).should.equal(chip(0))
    await key(chip(0), { key: 'Backspace' })
    // none is left
    await combobox.isFocusedAt('input').should.be.true()
    await a11yAudit()
  })
})

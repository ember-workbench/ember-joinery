import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { array, fn } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Command,
  CommandDialog,
  defaultFilter,
  matchesHotkey,
} from '@ember-joinery/primitives/command'
import { CommandDialogHarness, pressEscape, pressKey, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { CommandParts } from 'test-app/tests/helpers/harnesses/primitives/command'

const SUGGESTIONS = ['Calendar', 'Search Emoji', 'Calculator']
const SETTINGS = ['Profile', 'Billing', 'Settings']

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

class Choices {
  values: string[] = []
  events: Event[] = []
  choose = (value: string, event?: Event) => {
    this.values.push(value)
    if (event) this.events.push(event)
  }
}

module('Integration | primitives | command', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders cmdk's anatomy, with the first item selected", async function () {
    await render(
      <template>
        <Command @name="menu" as |c|>
          <c.Input placeholder="Type a command or search..." />
          <c.List>
            <c.Empty>No results found.</c.Empty>
            <c.Group @heading="Suggestions">
              {{#each SUGGESTIONS as |label|}}
                <c.Item>{{label}}</c.Item>
              {{/each}}
            </c.Group>
            <c.Separator />
            <c.Group @heading="Settings">
              {{#each SETTINGS as |label|}}
                <c.Item>{{label}}</c.Item>
              {{/each}}
            </c.Group>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts('menu')
    await command.attributeOf('element', 'cmdk-root').should.equal('')
    await command.attributeOf('element', 'tabindex').should.equal('-1')
    await command.attributeOf('element', 'data-test-jn').should.equal('command')
    await command.tagNameOf('input').should.equal('input')
    await command.attributeOf('input', 'type').should.equal('text')
    await command.attributeOf('input', 'role').should.equal('combobox')
    await command.attributeOf('input', 'aria-autocomplete').should.equal('list')
    await command.attributeOf('input', 'aria-expanded').should.equal('true')
    await command.attributeOf('input', 'aria-controls').should.equal(command.list.id)
    await command.attributeOf('input', 'autocomplete').should.equal('off')
    await command.attributeOf('input', 'spellcheck').should.equal('false')
    await command.attributeOf('input', 'cmdk-input').should.equal('')
    // no @label, so nothing labels it
    await command.attributeOf('input', 'aria-labelledby').should.be.null()
    await command.attributeOf('list', 'role').should.equal('listbox')
    await command.attributeOf('list', 'tabindex').should.equal('-1')
    await command.attributeOf('list', 'aria-label').should.equal('Suggestions')
    await command.attributeOf('list', 'cmdk-list').should.equal('')
    await command.locate('sizer').should.not.be.absent()

    // values are their text
    await command.read('itemValues').should.eql([...SUGGESTIONS, ...SETTINGS])
    for (const item of command.items) {
      await command.attributeOf(item, 'role').should.equal('option')
      await command.attributeOf(item, 'cmdk-item').should.equal('')
      await command.attributeOf(item, 'aria-disabled').should.equal('false')
      await command.attributeOf(item, 'data-disabled').should.equal('false')
    }
    await command.read('headings').should.eql(['Suggestions', 'Settings'])
    const [group] = command.groups
    await command.attributeOf(group!, 'role').should.equal('presentation')
    await command.attributeOf(group!, 'cmdk-group').should.equal('')
    const heading = command.headingOf(group!)
    await command.attributeOf(heading, 'aria-hidden').should.equal('true')
    await command.textOf(heading).should.equal('Suggestions')
    await command.attributeOf(command.groupItemsOf(group!), 'role').should.equal('group')
    await command
      .attributeOf(command.groupItemsOf(group!), 'aria-labelledby')
      .should.equal(heading.id)
    await the(command.separators.length).should.equal(1)
    await command.attributeOf(command.separators[0]!, 'role').should.equal('separator')
    // a listbox holds only options and groups
    await command.attributeOf(command.separators[0]!, 'aria-hidden').should.equal('true')
    await command.read('isEmpty').should.be.false()
    await command.read('status').should.equal('6 results')
    await command.attributeOf(command.part('status'), 'role').should.equal('status')

    // the first item is selected
    await command.read('selected').should.equal('Calendar')
    await command.attributeOf(command.item('Calendar'), 'aria-selected').should.equal('true')
    await command.attributeOf(command.item('Calendar'), 'data-selected').should.equal('true')
    await command.attributeOf(command.item('Profile'), 'aria-selected').should.equal('false')
    await command.read('activeItem').should.equal(command.item('Calendar'))
    await command
      .attributeOf('list', 'aria-activedescendant')
      .should.equal(command.item('Calendar').id)
    await a11yAudit()
  })

  test('@label names the input with a visually hidden label', async function () {
    await render(
      <template>
        <Command @label="Command Menu" as |c|>
          <c.Input />
          <c.List><c.Item>Apple</c.Item></c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    const label = command.part('label')
    await command.tagNameOf(label).should.equal('label')
    await command.textOf(label).should.equal('Command Menu')
    await command.attributeOf(label, 'for').should.equal(command.input.id)
    await command.attributeOf('input', 'aria-labelledby').should.equal(label.id)
    // visually hidden
    await command.styleOf(label, 'position').should.equal('absolute')
    await a11yAudit()
  })

  test('typing filters the items and ranks the best first', async function () {
    await render(
      <template>
        <Command as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            <c.Empty>No results found.</c.Empty>
            <c.Group @heading="Suggestions">
              {{#each SUGGESTIONS as |label|}}
                <c.Item>{{label}}</c.Item>
              {{/each}}
            </c.Group>
            <c.Separator />
            <c.Group @heading="Settings">
              {{#each SETTINGS as |label|}}
                <c.Item>{{label}}</c.Item>
              {{/each}}
            </c.Group>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()

    await command.search('e')
    // cmdk's ranking: the start of a word (Emoji) beats a letter inside one
    await command.read('itemValues').should.eql(['Search Emoji', 'Calendar', 'Profile', 'Settings'])
    await command.read('groupValues', 'Suggestions').should.eql(['Search Emoji', 'Calendar'])
    // separators hide during a search
    await the(command.separators.length).should.equal(0)
    // the best match is selected
    await command.read('selected').should.equal('Search Emoji')
    await command.read('status').should.equal('4 results')
    await command.attributeOf(command.items[0]!, 'aria-posinset').should.equal('1')
    await command.attributeOf(command.items[0]!, 'aria-setsize').should.equal('4')
    // what the search hides is not rendered
    await command.read('hasItem', 'Billing').should.be.false()
    await a11yAudit()

    await command.search('cal')
    await command.read('itemValues').should.eql(['Calendar', 'Calculator'])
    // a group with nothing left hides
    await command.read('headings').should.eql(['Suggestions'])
    await the(command.parts('group')[1]!.hidden).should.be.true()

    await command.search('xyz')
    await command.read('isEmpty').should.be.true()
    await command.textOf('empty').should.equal('No results found.')
    await command.attributeOf('empty', 'role').should.equal('presentation')
    // a listbox holds options; with none to show, it is a plain element
    await command.attributeOf('list', 'role').should.be.null()
    await command.attributeOf('list', 'aria-label').should.be.null()
    await command.read('status').should.equal('0 results')
    await command.read('selected').should.be.null()
    await command.attributeOf('input', 'aria-activedescendant').should.be.null()
    await a11yAudit()

    await command.clear()
    // back in their own order
    await command.read('itemValues').should.eql([...SUGGESTIONS, ...SETTINGS])
    await the(command.separators.length).should.equal(1)
    await command.read('status').should.equal('6 results')
    await command.read('selected').should.equal('Calendar')
    for (const item of command.items) {
      // no order left behind
      await the(item.style.order).should.equal('')
      await command.attributeOf(item, 'aria-posinset').should.be.null()
    }
  })

  test('groups show by their best item, after the items outside a group', async function () {
    await render(
      <template>
        <Command as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            <c.Group @heading="Fruit">
              <c.Item>Pineapple</c.Item>
              <c.Item>Apple</c.Item>
            </c.Group>
            <c.Group @heading="Tools">
              <c.Item>Hammer</c.Item>
              <c.Item>App</c.Item>
            </c.Group>
            <c.Item>Appendix</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.search('app')
    await command.read('itemValues').should.eql(['Appendix', 'App', 'Apple', 'Pineapple'])
    await command.read('headings').should.eql(['Tools', 'Fruit'])
    await command.read('selected').should.equal('Appendix')
    await command.press('ArrowDown')
    // the keys follow the order they show in
    await command.read('selected').should.equal('App')
    await command.press('ArrowDown', { altKey: true })
    // and so does Alt
    await command.read('selected').should.equal('Apple')
    await a11yAudit()

    await command.clear()
    await command.read('itemValues').should.eql(['Pineapple', 'Apple', 'Hammer', 'App', 'Appendix'])
    await command.read('headings').should.eql(['Fruit', 'Tools'])
  })

  test('the default filter is cmdk’s', async function () {
    // case costs a little
    await the(defaultFilter('Calendar', 'calendar', [])).should.equal(1 * 0.9999 ** 1)
    await the(defaultFilter('apple', 'apple', [])).should.equal(1)
    await the(defaultFilter('apple', 'xyz', [])).should.equal(0)
    await the(
      defaultFilter('Search Emoji', 'e', []) > defaultFilter('Calendar', 'e', []),
    ).should.be.true()
    // keywords match too
    await the(defaultFilter('Apple', 'fruit', ['fruit']) > 0).should.be.true()
    await the(
      defaultFilter('cut-paste', 'cp', []) > defaultFilter('accept', 'cp', []),
    ).should.be.true()
  })

  test('keyboard: the arrows, Home and End move the selection; disabled items are passed over', async function () {
    const choices = new Choices()
    await render(
      <template>
        <Command @onSelect={{choices.choose}} as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            <c.Item>Apple</c.Item>
            <c.Item @disabled={{true}}>Banana</c.Item>
            <c.Item>Cherry</c.Item>
            <c.Item>Date</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.read('selected').should.equal('Apple')
    await command.read('isDisabled', 'Banana').should.be.true()
    await command.attributeOf(command.item('Banana'), 'data-disabled').should.equal('true')

    await command.press('ArrowDown')
    // past the disabled one
    await command.read('selected').should.equal('Cherry')
    // focus stays in the input
    await command.read('hasFocus').should.be.true()
    await command.read('activeItem').should.equal(command.item('Cherry'))
    await command.press('ArrowDown')
    await command.read('selected').should.equal('Date')
    await command.press('ArrowDown')
    // no wrapping without @loop
    await command.read('selected').should.equal('Date')
    await command.press('ArrowUp')
    await command.read('selected').should.equal('Cherry')
    await command.press('Home')
    await command.read('selected').should.equal('Apple')
    await command.press('End')
    await command.read('selected').should.equal('Date')
    await command.press('ArrowUp', { metaKey: true })
    // ⌘↑ to the first
    await command.read('selected').should.equal('Apple')
    await command.press('ArrowDown', { metaKey: true })
    // ⌘↓ to the last
    await command.read('selected').should.equal('Date')

    await command.press('Enter')
    // Enter chooses the selected item
    await the(choices.values).should.eql(['Date'])
    // as a click
    await the(choices.events[0] instanceof MouseEvent).should.be.true()
    await a11yAudit()
  })

  test('the Vim keys, @loop and @vimBindings', async function () {
    class State {
      @tracked vim = true
    }
    const state = new State()
    await render(
      <template>
        <Command @loop={{true}} @vimBindings={{state.vim}} as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            <c.Item>Apple</c.Item>
            <c.Item>Banana</c.Item>
            <c.Item>Cherry</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.press('ArrowUp')
    // @loop wraps round to the last
    await command.read('selected').should.equal('Cherry')
    await command.press('ArrowDown')
    // and back to the first
    await command.read('selected').should.equal('Apple')
    await command.press('n', { ctrlKey: true })
    // Ctrl+N
    await command.read('selected').should.equal('Banana')
    await command.press('j', { ctrlKey: true })
    // Ctrl+J
    await command.read('selected').should.equal('Cherry')
    await command.press('p', { ctrlKey: true })
    // Ctrl+P
    await command.read('selected').should.equal('Banana')
    await command.press('k', { ctrlKey: true })
    // Ctrl+K
    await command.read('selected').should.equal('Apple')
    await command.press('n')
    // n alone is a letter
    await command.read('selected').should.equal('Apple')

    state.vim = false
    await settled()
    await command.press('n', { ctrlKey: true })
    // off with @vimBindings={{false}}
    await command.read('selected').should.equal('Apple')
    await a11yAudit()
  })

  test('Alt and an arrow jump to the next or previous group', async function () {
    await render(
      <template>
        <Command as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            <c.Group @heading="Fruit">
              <c.Item>Apple</c.Item>
              <c.Item>Banana</c.Item>
            </c.Group>
            <c.Group @heading="Vegetables">
              <c.Item>Carrot</c.Item>
              <c.Item>Daikon</c.Item>
            </c.Group>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.press('ArrowDown', { altKey: true })
    await command.read('selected').should.equal('Carrot')
    await command.press('ArrowDown')
    await command.press('ArrowUp', { altKey: true })
    await command.read('selected').should.equal('Apple')
    await a11yAudit()
  })

  test('while an input method composes, the keys are its own', async function () {
    await render(
      <template>
        <Command as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            <c.Item>Apple</c.Item>
            <c.Item>Banana</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.locate('input').focus()
    command.input.dispatchEvent(
      new KeyboardEvent('keydown', { key: 'ArrowDown', isComposing: true, bubbles: true }),
    )
    await settled()
    await command.read('selected').should.equal('Apple')
    await a11yAudit()
  })

  test('the pointer selects what it moves over, and a click chooses', async function () {
    const choices = new Choices()
    const own = new Choices()
    await render(
      <template>
        <Command @onSelect={{choices.choose}} as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            <c.Item>Apple</c.Item>
            <c.Item @disabled={{true}} @onSelect={{own.choose}}>Banana</c.Item>
            <c.Item @value="cherry" @onSelect={{own.choose}}>Cherry</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.hover('cherry')
    await command.read('selected').should.equal('cherry')
    await command.hover('Banana')
    // not a disabled item
    await command.read('selected').should.equal('cherry')
    await command.choose('Banana')
    // nor does a click choose it
    await the(own.values).should.eql([])

    await command.choose('cherry')
    // the item's @onSelect, with its @value
    await the(own.values).should.eql(['cherry'])
    // and the command's
    await the(choices.values).should.eql(['cherry'])
    await the(choices.events[0] instanceof MouseEvent).should.be.true()
    await a11yAudit()
  })

  test('@disablePointerSelection leaves the selection to the keys', async function () {
    await render(
      <template>
        <Command @disablePointerSelection={{true}} as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            <c.Item>Apple</c.Item>
            <c.Item>Banana</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.hover('Banana')
    await command.read('selected').should.equal('Apple')
    await a11yAudit()
  })

  test('controlled: @value and @onValueChange, @search and @onSearchChange', async function () {
    class State {
      @tracked value = 'Banana'
      @tracked search = ''
      values: string[] = []
      searches: string[] = []
      setValue = (value: string) => {
        this.values.push(value)
        this.value = value
      }
      setSearch = (search: string) => {
        this.searches.push(search)
        this.search = search.toLowerCase()
      }
    }
    const state = new State()
    await render(
      <template>
        <Command
          @value={{state.value}}
          @onValueChange={{state.setValue}}
          @search={{state.search}}
          @onSearchChange={{state.setSearch}}
          as |c|
        >
          <c.Input aria-label="Search" />
          <c.List>
            <c.Item>Apple</c.Item>
            <c.Item>Banana</c.Item>
            <c.Item>Cherry</c.Item>
          </c.List>
          <output data-test-search>{{c.search}}</output>
          <output data-test-value>{{c.value}}</output>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.read('selected').should.equal('Banana')
    await fixture('value').textOf().should.equal('Banana')

    await command.press('ArrowDown')
    await the(state.values).should.eql(['Cherry'])
    await command.read('selected').should.equal('Cherry')

    state.value = 'Apple'
    await settled()
    // it follows @value
    await command.read('selected').should.equal('Apple')

    await command.search('CH')
    await the(state.searches).should.eql(['CH'])
    // the input shows the search you keep
    await command.read('query').should.equal('ch')
    await fixture('search').textOf().should.equal('ch')
    await command.read('itemValues').should.eql(['Cherry'])
    await command.read('selected').should.equal('Cherry')

    state.search = ''
    await settled()
    await command.read('query').should.equal('')
    await the(command.itemValues.length).should.equal(3)
    await a11yAudit()
  })

  test('@defaultSearch and @defaultValue', async function () {
    await render(
      <template>
        <Command @defaultSearch="b" as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            <c.Item>Apple</c.Item>
            <c.Item>Banana</c.Item>
            <c.Item>Blueberry</c.Item>
          </c.List>
        </Command>
        <Command @defaultValue="Cherry" @name="value" as |c|>
          <c.Input aria-label="Other search" />
          <c.List @label="Other suggestions">
            <c.Item>Apple</c.Item>
            <c.Item>Cherry</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.read('query').should.equal('b')
    // it starts filtered
    await command.read('itemValues').should.eql(['Banana', 'Blueberry'])
    await command.read('selected').should.equal('Banana')
    await the(new CommandParts('value').selected).should.equal('Cherry')
    await a11yAudit()
  })

  test('@value, @keywords, @filter and @shouldFilter', async function () {
    const startsWith = (value: string, search: string) =>
      value.toLowerCase().startsWith(search.toLowerCase()) ? 1 : 0
    await render(
      <template>
        <Command @name="keywords" as |c|>
          <c.Input aria-label="Keywords" />
          <c.List @label="Fruit">
            <c.Item @value="apple" @keywords={{array "fruit" " red "}}>Apple</c.Item>
            <c.Item @value="  carrot  ">Carrot</c.Item>
          </c.List>
        </Command>
        <Command @name="filter" @filter={{startsWith}} as |c|>
          <c.Input aria-label="Filter" />
          <c.List @label="Starts with">
            <c.Item>Banana</c.Item>
            <c.Item>Cabbage</c.Item>
          </c.List>
        </Command>
        <Command @name="unfiltered" @shouldFilter={{false}} as |c|>
          <c.Input aria-label="Unfiltered" />
          <c.List @label="All">
            <c.Item>Banana</c.Item>
            <c.Item>Cabbage</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const keywords = new CommandParts('keywords')
    // values are trimmed
    await keywords.read('itemValues').should.eql(['apple', 'carrot'])
    await keywords.search('red')
    // a keyword matches
    await keywords.read('itemValues').should.eql(['apple'])

    const filter = new CommandParts('filter')
    await filter.search('a')
    // cmdk's filter would match both; this one matches neither
    await filter.read('itemValues').should.eql([])
    await filter.search('ca')
    await filter.read('itemValues').should.eql(['Cabbage'])

    const unfiltered = new CommandParts('unfiltered')
    await unfiltered.search('zzz')
    // nothing is filtered
    await unfiltered.read('itemValues').should.eql(['Banana', 'Cabbage'])
    await unfiltered.read('status').should.equal('2 results')
    await a11yAudit()
  })

  test('@forceMount items and groups, and @alwaysRender separators', async function () {
    await render(
      <template>
        <Command as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            <c.Empty>No results found.</c.Empty>
            <c.Group @heading="Always" @forceMount={{true}}>
              <c.Item @forceMount={{true}}>Help</c.Item>
            </c.Group>
            <c.Separator @alwaysRender={{true}} />
            <c.Item>Apple</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    // a forced item is not a result
    await command.read('status').should.equal('1 result')
    await command.search('apple')
    // it shows, and its group keeps its place ahead of the ranked items, as in cmdk
    await command.read('itemValues').should.eql(['Help', 'Apple'])
    await command.read('headings').should.eql(['Always'])
    await the(command.separators.length).should.equal(1)
    await command.search('zzz')
    await command.read('isEmpty').should.be.true()
    await command.read('itemValues').should.eql(['Help'])
    await a11yAudit()
  })

  test('items can come, go and change their text', async function () {
    class State {
      @tracked fruit = ['Apple', 'Banana']
      @tracked label = 'Cherry'
    }
    const state = new State()
    await render(
      <template>
        <Command as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            {{#each state.fruit as |fruit|}}
              <c.Item>{{fruit}}</c.Item>
            {{/each}}
            <c.Item>{{state.label}}</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.read('status').should.equal('3 results')

    state.fruit = ['Apricot', 'Apple', 'Banana']
    await settled()
    await command.read('itemValues').should.eql(['Apricot', 'Apple', 'Banana', 'Cherry'])
    await command.read('status').should.equal('4 results')

    state.label = 'Date'
    await settled()
    await command.search('date')
    // it searches the new text
    await command.read('itemValues').should.eql(['Date'])

    await command.clear()
    await command.read('selected').should.equal('Apricot')
    state.fruit = ['Banana']
    await settled()
    // the selected item went, so the first is
    await command.read('selected').should.equal('Banana')
    await a11yAudit()
  })

  test('@resultsText says the count in your words', async function () {
    const resultsText = (count: number) => `${count} résultats`
    await render(
      <template>
        <Command @resultsText={{resultsText}} as |c|>
          <c.Input aria-label="Rechercher" />
          <c.List @label="Suggestions">
            <c.Item>Pomme</c.Item>
            <c.Item>Poire</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.read('status').should.equal('2 résultats')
    await command.search('pom')
    await command.read('status').should.equal('1 résultats')
    await a11yAudit()
  })

  test('@hotkey calls @onOpen from anywhere on the page', async function () {
    class State {
      opened = 0
      open = () => this.opened++
    }
    const state = new State()
    await render(
      <template>
        <button type="button" data-test-elsewhere>Elsewhere</button>
        <Command @hotkey="mod+k" @onOpen={{state.open}} as |c|>
          <c.Input aria-label="Search" />
          <c.List><c.Item>Apple</c.Item></c.List>
        </Command>
      </template>,
    )
    const palette = new CommandDialogHarness()
    await fixture('elsewhere').locate().focus()
    await palette.pressHotkey('mod+k')
    await the(state.opened).should.equal(1)
    await palette.pressHotkey('shift+mod+k')
    // every other modifier must be up
    await the(state.opened).should.equal(1)

    const event = new KeyboardEvent('keydown', { key: 'k', ctrlKey: true, metaKey: true })
    // only the platform’s mod key
    await the(matchesHotkey(event, 'mod+k')).should.be.false()
    await the(
      matchesHotkey(new KeyboardEvent('keydown', { key: 'K', altKey: true }), 'alt+k'),
    ).should.be.true()
    await a11yAudit()
  })

  test('@hotkey ignores a keydown that has no key, as autofill sends', async function () {
    class State {
      opened = 0
      open = () => this.opened++
    }
    const state = new State()
    await render(
      <template>
        <Command @hotkey="mod+k" @onOpen={{state.open}} as |c|>
          <c.Input aria-label="Search" />
          <c.List><c.Item>Apple</c.Item></c.List>
        </Command>
      </template>,
    )
    // Chrome's autofill sends a plain Event, with no `key`
    const keyless = new Event('keydown', { bubbles: true }) as KeyboardEvent
    await the(matchesHotkey(keyless, 'mod+k')).should.be.false()
    document.body.dispatchEvent(new Event('keydown', { bubbles: true }))
    await settled()
    await the(state.opened).should.equal(0)
    await a11yAudit()
  })

  test('an item that is a link: Enter clicks it, and a modified click leaves the command be', async function () {
    const choices = new Choices()
    const stay = (event: Event) => event.preventDefault()
    await render(
      <template>
        <Command @onSelect={{choices.choose}} as |c|>
          <c.Input aria-label="Search" />
          <c.List {{on "click" stay}}>
            <c.Item @as="a" href="#settings">Settings</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.tagNameOf(command.item('Settings')).should.equal('a')
    await command.attributeOf(command.item('Settings'), 'role').should.equal('option')

    let clicks = 0
    command.item('Settings').addEventListener('click', () => clicks++)
    await command.press('Enter')
    // Enter is a real click on the link
    await the(clicks).should.equal(1)
    await the(choices.values).should.eql(['Settings'])

    await command.metaClick('Settings')
    // a ⌘-click opens it elsewhere
    await the(choices.values).should.eql(['Settings'])
    await a11yAudit()
  })

  test('focus on the root goes back to the input when the selection moves', async function () {
    await render(
      <template>
        <Command as |c|>
          <c.Input aria-label="Search" />
          <c.List>
            <c.Item>Apple</c.Item>
            <c.Item>Banana</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.locate().focus()
    await pressKey('ArrowDown')
    await command.read('selected').should.equal('Banana')
    await command.read('hasFocus').should.be.true()
    await a11yAudit()
  })

  test('RTL: the keys are the same, up and down', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Command as |c|>
            <c.Input aria-label="بحث" />
            <c.List @label="اقتراحات">
              <c.Item>التقويم</c.Item>
              <c.Item>الآلة الحاسبة</c.Item>
            </c.List>
          </Command>
        </DirectionProvider>
      </template>,
    )
    const command = new CommandParts()
    await command.styleOf('element', 'direction').should.equal('rtl')
    await command.press('ArrowDown')
    await command.read('selected').should.equal('الآلة الحاسبة')
    await command.press('ArrowLeft')
    // the inline arrows stay with the caret
    await command.read('selected').should.equal('الآلة الحاسبة')
    await a11yAudit()
  })

  test('CommandDialog: a command in a modal dialog, opened and closed by its hotkey', async function () {
    const choices = new Choices()
    await render(
      <template>
        <button type="button" data-test-before>Before</button>
        <CommandDialog @hotkey="mod+k" @name="palette" as |d|>
          <Command @onSelect={{fn d.setOpen false}} as |c|>
            <c.Input placeholder="Type a command or search..." />
            <c.List>
              <c.Item @onSelect={{choices.choose}}>Calendar</c.Item>
              <c.Item>Calculator</c.Item>
            </c.List>
          </Command>
        </CommandDialog>
      </template>,
    )
    const palette = new CommandDialogHarness('palette')
    await palette.read('isOpen').should.be.false()
    await palette.read('content').should.be.null()

    await fixture('before').locate().focus()
    await palette.pressHotkey('mod+k')
    await palette.read('isOpen').should.be.true()
    await palette.read('isModal').should.be.true()
    await palette.read('isInTopLayer').should.be.true()
    await palette.read('label').should.equal('Command Palette')
    await palette.read('descriptionText').should.equal('Search for a command to run...')
    await palette.attributeOf('content', 'cmdk-dialog').should.equal('')
    await palette.attributeOf('overlay', 'cmdk-overlay').should.equal('')
    // focus moves into the input
    await palette.command.read('hasFocus').should.be.true()
    await a11yAudit()

    await palette.command.search('calc')
    await palette.command.press('Enter')
    // choosing closes it
    await palette.read('isOpen').should.be.false()
    // focus goes back
    await fixture('before').isFocusedAt().should.be.true()

    await palette.pressHotkey('mod+k')
    await palette.command.press('Enter')
    await the(choices.values).should.eql(['Calendar'])

    await palette.pressHotkey('mod+k')
    await palette.read('isOpen').should.be.true()
    await palette.pressHotkey('mod+k')
    // the hotkey closes it too
    await palette.read('isOpen').should.be.false()

    await palette.pressHotkey('mod+k')
    await pressEscape()
    // Escape closes it
    await palette.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('CommandDialog: controlled, with a title and description of your own', async function () {
    class State {
      @tracked open = false
      setOpen = (open: boolean) => (this.open = open)
    }
    const state = new State()
    await render(
      <template>
        <button type="button" data-test-open {{on "click" (fn state.setOpen true)}}>Open Menu</button>
        <CommandDialog
          @open={{state.open}}
          @onOpenChange={{state.setOpen}}
          @title="Palette"
          @description="Run a command"
          @overlayClass="backdrop"
          class="palette"
        >
          <Command as |c|>
            <c.Input aria-label="Search" />
            <c.List><c.Item>Apple</c.Item></c.List>
          </Command>
        </CommandDialog>
      </template>,
    )
    await fixture('open').locate().click()
    const palette = new CommandDialogHarness()
    await palette.read('isOpen').should.be.true()
    await palette.read('label').should.equal('Palette')
    await palette.read('descriptionText').should.equal('Run a command')
    // its attributes go on the dialog
    await palette.classesOf('content').should.include('palette')
    // @overlayClass on the overlay
    await palette.classesOf('overlay').should.include('backdrop')
    await palette.pressEscape()
    await the(state.open).should.be.false()
    await fixture('open').isFocusedAt().should.be.true()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { blur, render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  Typeahead,
  getNextMatch,
  isTypeaheadKey,
  typeahead,
} from '@ember-joinery/primitives/typeahead'
import { RovingFocusGroup } from '@ember-joinery/primitives/roving-focus'
import { RovingFocusGroupHarness, pressKey, typeKeys, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

const FRUIT = ['Apple', 'Banana', 'Blueberry', 'Cherry', 'blackcurrant']

function wait(ms: number): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms))
}

function focusedText(): string {
  return (document.activeElement?.textContent ?? '').trim()
}

module('Integration | primitives | typeahead', function (hooks) {
  setupRenderingTest(hooks)

  test('getNextMatch finds the next item starting with the search, as Radix does', async function () {
    await render(
      <template>
        <p>Matching only.</p>
      </template>,
    )
    // from nothing, the first match
    await the(getNextMatch(FRUIT, 'b')).should.equal('Banana')
    // one letter moves on
    await the(getNextMatch(FRUIT, 'b', 'Banana')).should.equal('Blueberry')
    // and wraps round
    await the(getNextMatch(FRUIT, 'b', 'blackcurrant')).should.equal('Banana')
    // ignoring case
    await the(getNextMatch(FRUIT, 'BL', 'Banana')).should.equal('Blueberry')
    // a longer search can stay on the current item, so nothing moves
    await the(getNextMatch(FRUIT, 'bl', 'Blueberry')).should.equal(undefined)
    await the(getNextMatch(FRUIT, 'bla', 'Blueberry')).should.equal('blackcurrant')
    // one letter repeated cycles through the items with it
    await the(getNextMatch(FRUIT, 'bbb', 'Banana')).should.equal('Blueberry')
    await the(getNextMatch(FRUIT, 'z')).should.equal(undefined)
    // the only match is current
    await the(getNextMatch(['Apple'], 'a', 'Apple')).should.equal(undefined)

    const items = [{ label: 'One' }, { label: 'Two' }, { label: 'Three' }]
    // with textOf, any items
    await the(getNextMatch(items, 't', items[1], item => item.label)).should.equal(items[2])
    await a11yAudit()
  })

  test('isTypeaheadKey: one printable character, with no Ctrl, Alt or Meta', async function () {
    await render(
      <template>
        <p>Keys only.</p>
      </template>,
    )
    const key = (k: string, mods: Partial<KeyboardEvent> = {}) =>
      isTypeaheadKey({ key: k, ctrlKey: false, altKey: false, metaKey: false, ...mods })
    await the(key('a')).should.be.true()
    // Shift for capitals is fine
    await the(key('A')).should.be.true()
    await the(key(' ')).should.be.true()
    await the(key('ArrowDown')).should.be.false()
    await the(key('a', { ctrlKey: true })).should.be.false()
    await the(key('a', { metaKey: true })).should.be.false()
    await the(key('a', { altKey: true })).should.be.false()
    await a11yAudit()
  })

  test('Typeahead keeps what was typed until its timeout passes', async function () {
    await render(
      <template>
        <p>Search only.</p>
      </template>,
    )
    const search = new Typeahead({ timeout: 30 })
    await the(search.isTyping).should.be.false()
    await the(search.type('b')).should.equal('b')
    await the(search.type('a')).should.equal('ba')
    await the(search.isTyping).should.be.true()
    await wait(60)
    // cleared after the timeout
    await the(search.search).should.equal('')
    search.type('c')
    search.reset()
    await the(search.search).should.equal('')
    search.dispose()
    await a11yAudit()
  })

  test('{{typeahead}} moves focus to the item whose text starts with what is typed', async function () {
    await render(
      <template>
        <div id="list" role="listbox" aria-label="Fruit" {{typeahead}}>
          <div role="option" aria-selected="false" tabindex="-1" data-test-first>Apple</div>
          <div role="option" aria-selected="false" tabindex="-1">Banana</div>
          <div
            role="option"
            aria-selected="false"
            tabindex="-1"
            aria-disabled="true"
          >Blackberry</div>
          <div role="option" aria-selected="false" tabindex="-1">Blueberry</div>
          <div role="option" aria-selected="false" tabindex="-1"> Cherry </div>
        </div>
      </template>,
    )
    await fixture('first').locate().focus()
    await typeKeys('b')
    await the(focusedText()).should.equal('Banana')
    await typeKeys('l')
    // "bl", past the disabled Blackberry
    await the(focusedText()).should.equal('Blueberry')
    await typeKeys('C')
    // "blc" matches nothing, so focus stays
    await the(focusedText()).should.equal('Blueberry')

    await blur()
    await fixture('first').locate().focus()
    await typeKeys('ch')
    // focus leaving cleared the search; text is trimmed
    await the(focusedText()).should.equal('Cherry')
    await a11yAudit()
  })

  test('the search clears a moment after the last key', async function () {
    await render(
      <template>
        <div role="listbox" aria-label="Fruit" {{typeahead timeout=30}}>
          <div role="option" aria-selected="false" tabindex="-1" data-test-first>Apple</div>
          <div role="option" aria-selected="false" tabindex="-1">Banana</div>
          <div role="option" aria-selected="false" tabindex="-1">Avocado</div>
        </div>
      </template>,
    )
    await fixture('first').locate().focus()
    await typeKeys('b')
    await the(focusedText()).should.equal('Banana')
    await wait(60)
    await typeKeys('a')
    // a new search, "a", not "ba"
    await the(focusedText()).should.equal('Avocado')
    await a11yAudit()
  })

  test('while a search is under way, Space is part of it and presses nothing', async function () {
    await render(
      <template>
        <div role="menu" aria-label="Actions" {{typeahead}}>
          <button type="button" role="menuitem" data-test-first>New tab</button>
          <button type="button" role="menuitem">New window</button>
          <button type="button" role="menuitem">Print</button>
        </div>
      </template>,
    )
    await fixture('first').locate().focus()
    // a Space on its own presses the item
    await the(await pressKey(' ')).should.be.false()
    await typeKeys('new')
    // during a search, Space is prevented
    await the(await pressKey(' ')).should.be.true()
    await typeKeys('w')
    // "new w"
    await the(focusedText()).should.equal('New window')
    await a11yAudit()
  })

  test("it hears keys before the items do, so an item's own Space handler sees the search", async function () {
    const seen: boolean[] = []
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === ' ') seen.push(event.defaultPrevented)
    }
    await render(
      <template>
        <div role="listbox" aria-label="Fruit" {{typeahead}}>
          <div
            role="option"
            aria-selected="false"
            tabindex="-1"
            data-test-first
            {{on "keydown" onKeyDown}}
          >
            Passion fruit
          </div>
          <div role="option" aria-selected="false" tabindex="-1" {{on "keydown" onKeyDown}}>
            Pear
          </div>
        </div>
      </template>,
    )
    await fixture('first').locate().focus()
    await pressKey(' ')
    await typeKeys('pa')
    await pressKey(' ')
    // prevented only while a search is under way
    await the(seen).should.eql([false, true])
    await a11yAudit()
  })

  test('items, textValue, onMatch and disabled change what it searches and does', async function () {
    const matches: string[] = []
    const onMatch = (item: HTMLElement) => matches.push(item.id)
    const items = () => fixture('item').elements
    const textValue = (item: HTMLElement) => item.dataset['label'] ?? ''
    await render(
      <template>
        <div
          id="custom"
          role="group"
          aria-label="Custom"
          {{typeahead items=items textValue=textValue onMatch=onMatch}}
        >
          <button id="first" type="button" data-test-first>Start</button>
          <span id="x" data-test-item data-label="Xylophone">🎵</span>
          <span id="y" data-test-item data-label="Yak">🐂</span>
        </div>
        <div id="off" role="group" aria-label="Off" {{typeahead disabled=true}}>
          <button id="off-a" type="button" data-test-off-a>Alpha</button>
          <button id="off-b" type="button">Beta</button>
        </div>
      </template>,
    )
    await fixture('first').locate().focus()
    await typeKeys('y')
    // onMatch hears the match, by its textValue
    await the(matches).should.eql(['y'])
    // and focus is left to it
    await fixture('first').isFocusedAt().should.be.true()

    await fixture('off-a').locate().focus()
    await typeKeys('b')
    // disabled: nothing happens
    await fixture('off-a').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('with a roving focus group: arrows move, and so does typing', async function () {
    await render(
      <template>
        <RovingFocusGroup
          @name="menu"
          @orientation="vertical"
          role="menu"
          aria-label="File"
          {{typeahead}}
          as |group|
        >
          <group.Item @tabStopId="open" role="menuitem">Open</group.Item>
          <group.Item @tabStopId="save" role="menuitem">Save</group.Item>
          <group.Item @tabStopId="share" role="menuitem">Share</group.Item>
        </RovingFocusGroup>
      </template>,
    )
    const menu = new RovingFocusGroupHarness('menu')
    await menu.focus('open')
    await typeKeys('sh')
    await menu.read('focused').should.equal('share')
    // the tab stop follows
    await menu.read('tabStop').should.equal('share')
    await menu.press('ArrowUp')
    await menu.read('focused').should.equal('save')
    await a11yAudit()
  })
})

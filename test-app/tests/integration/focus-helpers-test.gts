import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { focus, getRootElement, render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { pressKey, tab, tabOrder, the, typeKeys } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** Whether the test's own element with this id has focus. */
const focused = (id: string) => FixtureHarness.byId(id).isFocusedAt()

function ids(elements: Element[]): string[] {
  return elements.map(element => element.id)
}

module('Integration | test-support | focus', function (hooks) {
  setupRenderingTest(hooks)

  test('tabOrder lists what the Tab key visits, in the order a browser visits it', async function () {
    await render(
      <template>
        <button id="a" type="button">A</button>
        <button id="skipped" type="button" tabindex="-1">Skipped</button>
        <button id="disabled" type="button" disabled>Disabled</button>
        {{! eslint-disable-next-line ember/template-link-href-attributes -- The test is about a link that takes no focus. }}
        <a id="no-href">Not a link</a>
        <a id="link" href="#here">Link</a>
        <div hidden><button id="hidden" type="button">x</button></div>
        <div inert><button id="inert" type="button">x</button></div>
        <details><summary id="summary">More</summary><button
            id="closed"
            type="button"
          >x</button></details>
        <fieldset>
          <legend>Size</legend>
          <label><input id="small" type="radio" name="size" /> Small</label>
          <label><input id="large" type="radio" name="size" checked /> Large</label>
        </fieldset>
        <fieldset>
          <legend>Colour</legend>
          <label><input id="red" type="radio" name="colour" /> Red</label>
          <label><input id="blue" type="radio" name="colour" /> Blue</label>
        </fieldset>
      </template>,
    )
    await the(ids(tabOrder(getRootElement() as Element))).should.eql([
      'a',
      'link',
      'summary',
      'large',
      'red',
      'blue',
    ])
    await a11yAudit()
  })

  test('tabOrder puts positive tabindexes first, lowest first', async function () {
    await render(
      <template>
        <p>Positive tabindexes fail the audit, so they stay off the page.</p>
      </template>,
    )
    const container = document.createElement('div')
    container.innerHTML = `
      <button id="zero" type="button">Zero</button>
      <button id="two" type="button" tabindex="2">Two</button>
      <button id="one" type="button" tabindex="1">One</button>
      <button id="also-one" type="button" tabindex="1">Also one</button>`
    ;(getRootElement() as Element).append(container)
    await the(ids(tabOrder(container))).should.eql(['one', 'also-one', 'two', 'zero'])
    container.remove()
    await a11yAudit()
  })

  test('tab() moves focus through the tab order, and Shift+Tab back', async function () {
    await render(
      <template>
        <button id="a" type="button">A</button>
        <div id="group" tabindex="-1">
          <button id="b" type="button">B</button>
        </div>
        <button id="c" type="button">C</button>
      </template>,
    )
    await FixtureHarness.byId('a').locate().focus()
    await tab()
    await focused('b').should.be.true()
    await tab()
    await focused('c').should.be.true()
    await tab({ shift: true })
    await focused('b').should.be.true()

    await FixtureHarness.byId('group').locate().focus()
    await tab()
    // from an element outside the order, to the next one after it
    await focused('b').should.be.true()
    await a11yAudit()
  })

  test('tab() leaves the page after the last element, and respects preventDefault()', async function () {
    const stay = (event: KeyboardEvent) => {
      if (event.key === 'Tab') event.preventDefault()
    }
    await render(
      <template>
        <button id="a" type="button" {{on "keydown" stay}}>A</button>
        <button id="b" type="button">B</button>
      </template>,
    )
    await FixtureHarness.byId('a').locate().focus()
    await tab()
    // the page kept focus where it was
    await focused('a').should.be.true()

    const last = tabOrder().at(-1)!
    await focus(last)
    await tab()
    // past the last, focus leaves the page
    await the(document.activeElement).should.equal(document.body)
    await a11yAudit()
  })

  test('pressKey and typeKeys send key events to the focused element', async function () {
    const keys: string[] = []
    const record = (event: KeyboardEvent) => {
      keys.push(`${event.type}:${event.key}${event.shiftKey ? '+shift' : ''}`)
      if (event.key === 'Enter') event.preventDefault()
    }
    await render(
      <template>
        <div id="target" tabindex="0" role="button" {{on "keydown" record}} {{on "keyup" record}}>
          Target
        </div>
      </template>,
    )
    await FixtureHarness.byId('target').locate().focus()
    await the(await pressKey('ArrowDown')).should.be.false()
    // it says when the keydown was prevented
    await the(await pressKey('Enter')).should.be.true()
    await pressKey('Tab', { shiftKey: true })
    // pressKey sends the key events only
    await focused('target').should.be.true()
    await typeKeys('ab')
    await the(keys).should.eql([
      'keydown:ArrowDown',
      'keyup:ArrowDown',
      'keydown:Enter',
      'keyup:Enter',
      'keydown:Tab+shift',
      'keyup:Tab+shift',
      'keydown:a',
      'keyup:a',
      'keydown:b',
      'keyup:b',
    ])
    await a11yAudit()
  })
})

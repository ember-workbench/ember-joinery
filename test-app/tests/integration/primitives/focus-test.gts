import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { focusElement, focusFirst, focusable, restoreFocus } from '@ember-joinery/primitives/focus'
import { the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

function ids(elements: Element[]): string[] {
  return elements.map(element => element.id)
}

/** The test's own element with this `id`, as a harness. */
const fixture = (id: string) => FixtureHarness.byId(id)

/** The test's own element with this `id`. */
function byId(id: string): HTMLElement {
  return fixture(id).element
}

module('Integration | primitives | focus', function (hooks) {
  setupRenderingTest(hooks)

  test('focusable finds what can take focus, and skips what is hidden, disabled or inert', async function () {
    await render(
      <template>
        <div id="container">
          <button id="button" type="button">Button</button>
          <button id="disabled" type="button" disabled>Disabled</button>
          <input id="input" aria-label="Input" />
          <input id="hidden-input" type="hidden" />
          <a id="link" href="#here">Link</a>
          {{! eslint-disable-next-line ember/template-link-href-attributes -- The test is about a link that takes no focus. }}
          <a id="no-href">Not a link</a>
          <div id="tabbable-div" tabindex="0">Tabbable</div>
          <div id="programmatic" tabindex="-1">Programmatic</div>
          <button id="hidden" type="button" hidden>Hidden</button>
          <div style="display: none"><button id="not-displayed" type="button">x</button></div>
          <button id="invisible" type="button" style="visibility: hidden">x</button>
          <div inert><button id="inert" type="button">x</button></div>
          <fieldset disabled><button id="in-fieldset" type="button">x</button></fieldset>
          <details>
            <summary id="summary">More</summary>
            <button id="in-closed-details" type="button">x</button>
          </details>
          <details open>
            <summary id="open-summary">Open</summary>
            <button id="in-open-details" type="button">y</button>
          </details>
        </div>
      </template>,
    )
    const container = byId('container')

    await the(ids(focusable.findAll({ container }))).should.eql([
      'button',
      'input',
      'link',
      'tabbable-div',
      'summary',
      'open-summary',
      'in-open-details',
    ])
    // with includeProgrammaticallyFocusable, tabindex="-1" counts too
    await the(
      ids(focusable.findAll({ container, includeProgrammaticallyFocusable: true })),
    ).should.eql([
      'button',
      'input',
      'link',
      'tabbable-div',
      'programmatic',
      'summary',
      'open-summary',
      'in-open-details',
    ])
    // `accept` filters the results
    await the(
      ids(focusable.findAll({ container, accept: element => element.tagName === 'BUTTON' })),
    ).should.eql(['button', 'in-open-details'])

    await the(focusable.isFocusable(byId('button'))).should.be.true()
    // programmatic focus counts by default
    await the(focusable.isFocusable(byId('programmatic'))).should.be.true()
    await the(
      focusable.isFocusable(byId('programmatic'), { includeProgrammaticallyFocusable: false }),
    ).should.be.false()
    for (const id of ['disabled', 'hidden', 'not-displayed', 'invisible', 'inert', 'in-fieldset']) {
      // ${id} can't take focus
      await the(focusable.isFocusable(byId(id))).should.be.false()
    }
    await the(focusable.isFocusable(byId('in-closed-details'))).should.be.false()
    // not in the page
    await the(focusable.isFocusable(document.createElement('button'))).should.be.false()
    await a11yAudit()
  })

  test('focusable finds the first, the last, and the ones before and after an element', async function () {
    await render(
      <template>
        <div id="container">
          <button id="a" type="button">A</button>
          <div id="group">
            <button id="b" type="button">B</button>
            <span id="text">Text</span>
            <button id="c" type="button">C</button>
          </div>
          <button id="d" type="button">D</button>
        </div>
      </template>,
    )
    const container = byId('container')
    await the(focusable.findFirst({ container })?.id).should.equal('a')
    await the(focusable.findLast({ container })?.id).should.equal('d')
    await the(focusable.findNext({ container, currentElement: byId('b') })?.id).should.equal('c')
    // from an element that takes no focus
    await the(focusable.findNext({ container, currentElement: byId('text') })?.id).should.equal('c')
    await the(focusable.findPrev({ container, currentElement: byId('text') })?.id).should.equal('b')
    // from a container, its own first child comes next
    await the(focusable.findNext({ container, currentElement: byId('group') })?.id).should.equal(
      'b',
    )
    await the(focusable.findNext({ container, currentElement: byId('d') })).should.be.undefined()
    await the(focusable.findPrev({ container, currentElement: byId('a') })).should.be.undefined()
    // nothing to find
    await the(focusable.findFirst({ container: byId('text') })).should.be.undefined()
    await a11yAudit()
  })

  test("focusFirst and focusElement work in a frame, whose focus is its own document's", async function () {
    await render(
      <template>
        <iframe id="frame" title="A frame"></iframe>
      </template>,
    )
    const frame = (byId('frame') as HTMLIFrameElement).contentDocument!
    frame.body.innerHTML =
      '<button id="one" type="button">One</button><button id="two" type="button">Two</button>'
    const one = frame.getElementById('one')!
    const two = frame.getElementById('two')!

    // an element of the frame takes focus
    await the(focusElement(one)).should.be.true()
    await the(frame.activeElement).should.equal(one)
    // focus moves on from the element focused in the frame
    await the(focusFirst([two])).should.be.true()
    await the(frame.activeElement).should.equal(two)
    // and stops at the element focused there
    await the(focusFirst([two, one])).should.be.false()
    await the(frame.activeElement).should.equal(two)
  })

  test('focusFirst focuses the first candidate that takes focus, and stops at the focused one', async function () {
    await render(
      <template>
        <button id="a" type="button" disabled>A</button>
        <button id="b" type="button">B</button>
        <button id="c" type="button">C</button>
        <input id="name" aria-label="Name" value="Ada" />
      </template>,
    )
    await the(focusFirst([null, byId('a'), byId('b'), byId('c')])).should.be.true()
    // the disabled one is passed over
    await fixture('b').isFocusedAt().should.be.true()

    // it stops at the element already focused
    await the(focusFirst([byId('b'), byId('c')])).should.be.false()
    await fixture('b').isFocusedAt().should.be.true()

    await the(focusElement(byId('name'), { select: true })).should.be.true()
    // Not `input`: a local of that name would be what <input> means in the template above.
    const field = byId('name') as HTMLInputElement
    await the(field.selectionStart).should.equal(0)
    // select: true selects the text
    await the(field.selectionEnd).should.equal(3)
    await the(focusElement(null)).should.be.false()
    await a11yAudit()
  })

  test('restoreFocus moves focus within when the focused element is removed', async function () {
    class State {
      @tracked items = ['Apple', 'Banana', 'Cherry']
      remove = (item: string) => (this.items = this.items.filter(other => other !== item))
    }
    const state = new State()

    await render(
      <template>
        <ul {{restoreFocus}}>
          {{#each state.items as |item|}}
            <li>
              <button id={{item}} type="button" {{on "click" (fn state.remove item)}}>
                Remove
                {{item}}
              </button>
            </li>
          {{/each}}
        </ul>
      </template>,
    )

    await fixture('Cherry').locate().focus()
    await fixture('Banana').locate().focus()
    await fixture('Banana').locate().click()
    await fixture('Banana').locate().should.be.absent()
    // to the element focused before it, which is still there
    await fixture('Cherry').isFocusedAt().should.be.true()

    await fixture('Cherry').locate().click()
    // with no history left, to the first focusable element
    await fixture('Apple').isFocusedAt().should.be.true()

    state.items = [...state.items, 'Damson']
    await settled()
    // adding elements moves nothing
    await fixture('Apple').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('restoreFocus leaves focus alone when the user moved it away', async function () {
    class State {
      @tracked items = ['Apple', 'Banana']
    }
    const state = new State()
    await render(
      <template>
        <ul {{restoreFocus}}>
          {{#each state.items as |item|}}
            <li><button id={{item}} type="button">{{item}}</button></li>
          {{/each}}
        </ul>
        <button id="outside" type="button">Outside</button>
      </template>,
    )

    await fixture('Banana').locate().focus()
    await fixture('Banana').locate().blur()
    state.items = ['Apple']
    await settled()
    // blurred focus stays blurred
    await the(document.activeElement).should.equal(document.body)

    await fixture('Apple').locate().focus()
    await fixture('outside').locate().focus()
    state.items = []
    await settled()
    // focus outside stays outside
    await fixture('outside').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('restoreFocus prefers `preferred`, and onRestore can take over', async function () {
    class State {
      @tracked items = ['Apple', 'Banana', 'Cherry']
      @tracked preferred: HTMLElement | null = null
      handled: string | undefined
      allow = true
      onRestore = (next: HTMLElement) => {
        this.handled = next.id
        return this.allow
      }
    }
    const state = new State()
    await render(
      <template>
        <ul {{restoreFocus preferred=state.preferred onRestore=state.onRestore}}>
          {{#each state.items as |item|}}
            <li><button id={{item}} type="button">{{item}}</button></li>
          {{/each}}
        </ul>
      </template>,
    )
    state.preferred = byId('Cherry')
    await settled()

    await fixture('Apple').locate().focus()
    await fixture('Banana').locate().focus()
    state.items = ['Apple', 'Cherry']
    await settled()
    await the(state.handled).should.equal('Cherry')
    // the preferred element comes before the history
    await fixture('Cherry').isFocusedAt().should.be.true()

    state.allow = false
    await fixture('Apple').locate().focus()
    state.items = ['Cherry']
    await settled()
    // onRestore hears where focus would go
    await the(state.handled).should.equal('Cherry')
    // and returning false keeps it there
    await the(document.activeElement).should.equal(document.body)
    await a11yAudit()
  })

  test('restoreFocus returns focus outside when its own element is removed', async function () {
    class State {
      @tracked open = false
      toggle = () => (this.open = !this.open)
      close = () => (this.open = false)
    }
    const state = new State()
    await render(
      <template>
        <button id="trigger" type="button" {{on "click" state.toggle}}>Menu</button>
        {{#if state.open}}
          <div role="menu" {{restoreFocus}}>
            <button id="item" role="menuitem" type="button" {{on "click" state.close}}>
              Close
            </button>
          </div>
        {{/if}}
      </template>,
    )

    await fixture('trigger').locate().click()
    await fixture('item').locate().focus()
    await fixture('item').locate().click()
    await fixture('item').locate().should.be.absent()
    // back to what was focused before it
    await fixture('trigger').isFocusedAt().should.be.true()

    await fixture('trigger').locate().click()
    await fixture('trigger').isFocusedAt().should.be.true()
    await fixture('trigger').locate().click()
    // closing it while focus was outside moves nothing
    await fixture('trigger').isFocusedAt().should.be.true()
    await a11yAudit()
  })
})

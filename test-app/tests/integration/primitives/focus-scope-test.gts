import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  FocusScope,
  addFocusGuards,
  createFocusScope,
  focusScope,
} from '@ember-joinery/primitives/focus-scope'
import { tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { FocusGuardsHarness } from 'test-app/tests/helpers/harnesses/primitives/focus-scope'

class Toggle {
  @tracked open = false
  @tracked items = ['one', 'two']
  show = () => (this.open = true)
  hide = () => (this.open = false)
}

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** How many focus guards the page has. */
function guards(): number {
  return new FocusGuardsHarness().guards.length
}

module('Integration | primitives | focus-scope', function (hooks) {
  setupRenderingTest(hooks)

  test('focus moves in when the scope starts, to the first tabbable element that is not a link', async function () {
    const state = new Toggle()
    await render(
      <template>
        <button id="open" data-test-open type="button" {{on "click" state.show}}>Open</button>
        {{#if state.open}}
          <FocusScope id="scope" data-test-scope role="group" aria-label="Edit">
            <a href="#help">Help</a>
            <input id="name" data-test-name aria-label="Name" value="Ada" />
            <button
              id="close"
              data-test-close
              type="button"
              {{on "click" state.hide}}
            >Close</button>
          </FocusScope>
        {{/if}}
      </template>,
    )
    await fixture('open').locate().click()
    await fixture('scope').attributeOf('element', 'tabindex').should.equal('-1')
    await fixture('scope').attributeOf('element', 'data-slot').should.equal('focus-scope')
    // links are passed over
    await fixture('name').isFocusedAt().should.be.true()
    const name = fixture('name').element as HTMLInputElement
    // and an input's text is selected
    await the(name.selectionEnd! - name.selectionStart!).should.equal(3)

    await fixture('close').locate().click()
    await fixture('scope').read('exists').should.be.false()
    // focus returns to where it was when the scope started
    await fixture('open').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('with nothing to focus inside, the scope itself takes focus', async function () {
    const state = new Toggle()
    await render(
      <template>
        <button id="open" data-test-open type="button" {{on "click" state.show}}>Open</button>
        {{#if state.open}}
          <FocusScope id="scope" data-test-scope role="note" aria-label="Note">Nothing to press.</FocusScope>
        {{/if}}
      </template>,
    )
    await fixture('open').locate().click()
    await fixture('scope').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('onMountAutoFocus and onUnmountAutoFocus can move focus themselves', async function () {
    const state = new Toggle()
    const events: string[] = []
    const keepFocus = (event: Event) => {
      events.push(event.type)
      event.preventDefault()
    }
    const toOther = (event: Event) => {
      events.push(event.type)
      event.preventDefault()
      fixture('other').element.focus()
    }
    await render(
      <template>
        <button id="open" data-test-open type="button" {{on "click" state.show}}>Open</button>
        <button id="other" data-test-other type="button">Other</button>
        {{#if state.open}}
          <FocusScope
            @onMountAutoFocus={{keepFocus}}
            @onUnmountAutoFocus={{toOther}}
            role="group"
            aria-label="Edit"
          >
            <button
              id="close"
              data-test-close
              type="button"
              {{on "click" state.hide}}
            >Close</button>
          </FocusScope>
        {{/if}}
      </template>,
    )
    await fixture('open').locate().click()
    // the mount focus was prevented
    await fixture('open').isFocusedAt().should.be.true()
    await fixture('close').locate().click()
    // the unmount focus went where the handler sent it
    await fixture('other').isFocusedAt().should.be.true()
    await the(events).should.eql(['focusScope.autoFocusOnMount', 'focusScope.autoFocusOnUnmount'])
    await a11yAudit()
  })

  test('@loop wraps Tab and Shift+Tab round the edges', async function () {
    await render(
      <template>
        <button id="before" data-test-before type="button">Before</button>
        <FocusScope @loop={{true}} role="group" aria-label="Edit">
          <button id="first" data-test-first type="button">First</button>
          <button id="middle" data-test-middle type="button" disabled>Disabled</button>
          <button id="last" data-test-last type="button">Last</button>
        </FocusScope>
        <button id="after" data-test-after type="button">After</button>
      </template>,
    )
    await fixture('first').isFocusedAt().should.be.true()
    await tab()
    // the disabled button is passed over
    await fixture('last').isFocusedAt().should.be.true()
    await tab()
    // Tab from the last goes to the first
    await fixture('first').isFocusedAt().should.be.true()
    await tab({ shift: true })
    // Shift+Tab from the first goes to the last
    await fixture('last').isFocusedAt().should.be.true()

    await fixture('after').locate().focus()
    // not trapped: focus can still leave
    await fixture('after').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('@trapped keeps focus in: Tab stops at the edges, and focus that leaves comes back', async function () {
    await render(
      <template>
        <button id="before" data-test-before type="button">Before</button>
        <FocusScope @trapped={{true}} role="group" aria-label="Edit">
          <button id="first" data-test-first type="button">First</button>
          <button id="last" data-test-last type="button">Last</button>
        </FocusScope>
        <button id="after" data-test-after type="button">After</button>
      </template>,
    )
    await fixture('first').isFocusedAt().should.be.true()
    await tab()
    await fixture('last').isFocusedAt().should.be.true()
    await tab()
    // without @loop, Tab stops at the last
    await fixture('last').isFocusedAt().should.be.true()
    await fixture('first').locate().focus()
    await tab({ shift: true })
    // and Shift+Tab at the first
    await fixture('first').isFocusedAt().should.be.true()

    await fixture('last').locate().focus()
    await fixture('after').locate().focus()
    // focus moved outside comes back to the last focused inside
    await fixture('last').isFocusedAt().should.be.true()
    await fixture('before').locate().click()
    // a click outside too
    await fixture('last').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('without @trapped or @loop, Tab leaves the scope as usual', async function () {
    await render(
      <template>
        <FocusScope role="group" aria-label="Edit">
          <button id="only" data-test-only type="button">Only</button>
        </FocusScope>
        <button id="after" data-test-after type="button">After</button>
      </template>,
    )
    await fixture('only').isFocusedAt().should.be.true()
    await tab()
    await fixture('after').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('@trapped brings focus back to the scope when the focused element is removed', async function () {
    const state = new Toggle()
    await render(
      <template>
        <FocusScope id="scope" data-test-scope @trapped={{true}} role="group" aria-label="List">
          {{#each state.items as |item|}}
            <button id={{item}} type="button">{{item}}</button>
          {{/each}}
        </FocusScope>
      </template>,
    )
    await FixtureHarness.byId('two').locate().focus()
    state.items = ['one']
    await settled()
    await fixture('scope').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('a trapped scope puts focus guards at the ends of <body> while it traps', async function () {
    const state = new Toggle()
    await render(
      <template>
        <button id="open" data-test-open type="button" {{on "click" state.show}}>Open</button>
        {{#if state.open}}
          <FocusScope @trapped={{true}} role="group" aria-label="Edit">
            <button
              id="close"
              data-test-close
              type="button"
              {{on "click" state.hide}}
            >Close</button>
          </FocusScope>
        {{/if}}
      </template>,
    )
    await the(guards()).should.equal(0)
    await fixture('open').locate().click()
    const all = new FocusGuardsHarness().guards
    await the(guards()).should.equal(2)
    // one at the start of <body>
    await the(document.body.firstElementChild).should.equal(all[0] ?? null)
    // one at the end
    await the(document.body.lastElementChild).should.equal(all[1] ?? null)
    await the(all[0]!.tabIndex).should.equal(0)

    const release = addFocusGuards()
    await fixture('close').locate().click()
    // shared: they stay while anyone holds them
    await the(guards()).should.equal(2)
    release()
    release()
    // and go with the last
    await the(guards()).should.equal(0)
    await a11yAudit()
  })

  test('a newer scope pauses the one before it, which resumes when it ends', async function () {
    const state = new Toggle()
    await render(
      <template>
        <FocusScope @trapped={{true}} role="group" aria-label="Outer">
          <button id="outer" data-test-outer type="button" {{on "click" state.show}}>Open inner</button>
        </FocusScope>
        {{#if state.open}}
          <FocusScope @trapped={{true}} role="group" aria-label="Inner">
            <button id="inner" data-test-inner type="button" {{on "click" state.hide}}>Close inner</button>
            <button id="inner-last" data-test-inner-last type="button">Last</button>
          </FocusScope>
        {{/if}}
      </template>,
    )
    await fixture('outer').isFocusedAt().should.be.true()
    await fixture('outer').locate().click()
    // the outer trap lets focus go to the newer scope
    await fixture('inner').isFocusedAt().should.be.true()
    await tab()
    await fixture('inner-last').isFocusedAt().should.be.true()
    await tab()
    // the inner scope traps
    await fixture('inner-last').isFocusedAt().should.be.true()

    await fixture('inner').locate().click()
    // focus returns to the outer scope
    await fixture('outer').isFocusedAt().should.be.true()
    await fixture('outer').locate().focus()
    await tab()
    // which traps again
    await fixture('outer').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('{{focusScope}} makes any element a scope, and keeps its own tabindex', async function () {
    class State {
      @tracked trapped = false
    }
    const state = new State()
    await render(
      <template>
        <section id="own" data-test-own tabindex="0" aria-label="Own" {{focusScope}}>Text</section>
      </template>,
    )
    // an element's own tabindex stays
    await fixture('own').attributeOf('element', 'tabindex').should.equal('0')

    await render(
      <template>
        <div
          id="plain"
          data-test-plain
          role="group"
          aria-label="Plain"
          {{focusScope trapped=state.trapped}}
        >
          <button id="inside" data-test-inside type="button">Inside</button>
        </div>
        <button id="outside" data-test-outside type="button">Outside</button>
      </template>,
    )
    // and one without gets tabindex="-1"
    await fixture('plain').attributeOf('element', 'tabindex').should.equal('-1')

    await fixture('inside').locate().focus()
    await fixture('outside').locate().focus()
    // not trapped yet
    await fixture('outside').isFocusedAt().should.be.true()

    state.trapped = true
    await settled()
    await fixture('inside').locate().focus()
    await fixture('outside').locate().focus()
    // trapped once the argument changes
    await fixture('inside').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('createFocusScope starts a scope on an element, and destroy() returns focus', async function () {
    await render(
      <template>
        <button id="start" data-test-start type="button">Start</button>
        <div id="panel" data-test-panel tabindex="-1" role="group" aria-label="Panel">
          <button id="panel-button" data-test-panel-button type="button">Inside</button>
        </div>
      </template>,
    )
    await fixture('start').locate().focus()
    const scope = createFocusScope(fixture('panel').element, { trapped: true })
    await settled()
    await fixture('panel-button').isFocusedAt().should.be.true()
    await the(scope.paused).should.be.false()

    scope.update({ trapped: false })
    await fixture('start').locate().focus()
    // update() stops the trap
    await fixture('start').isFocusedAt().should.be.true()

    await fixture('panel-button').locate().focus()
    scope.destroy()
    await settled()
    await fixture('start').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('only a plain Tab stops at the edges, and with nothing to focus it stays on the scope', async function () {
    await render(
      <template>
        <div id="panel" data-test-panel tabindex="-1" role="group" aria-label="Panel">
          <button id="only" data-test-only type="button">Only</button>
        </div>
        <div data-test-empty tabindex="-1" role="group" aria-label="Empty">Nothing</div>
      </template>,
    )
    const keydown = (id: string, init: { key: string; shiftKey?: boolean }) => {
      const event = new KeyboardEvent('keydown', { bubbles: true, cancelable: true, ...init })
      fixture(id).element.dispatchEvent(event)
      return event.defaultPrevented
    }
    const scope = createFocusScope(fixture('panel').element, { trapped: true, loop: true })
    await settled()
    await the(keydown('only', { key: 'Tab' })).should.be.true()
    await the(keydown('only', { key: 'Tab', shiftKey: true })).should.be.true()
    for (const modifier of ['altKey', 'ctrlKey', 'metaKey']) {
      await the(keydown('only', { key: 'Tab', [modifier]: true })).should.be.false()
    }
    await the(keydown('only', { key: 'a' })).should.be.false()
    scope.destroy()

    const empty = createFocusScope(fixture('empty').element, { trapped: true })
    await settled()
    await fixture('empty').isFocusedAt().should.be.true()
    await the(keydown('empty', { key: 'Tab' })).should.be.true()
    empty.destroy()
    await a11yAudit()
  })
})

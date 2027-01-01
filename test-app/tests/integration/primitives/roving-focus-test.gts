/* eslint-disable ember/template-no-nested-interactive -- A toolbar holds controls. */
import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled, triggerKeyEvent } from '@ember/test-helpers'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  RovingFocus,
  RovingFocusGroup,
  getFocusIntent,
} from '@ember-joinery/primitives/roving-focus'
import { RovingFocusGroupHarness, tab, the } from '@ember-joinery/test-support'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | primitives | roving-focus', function (hooks) {
  setupRenderingTest(hooks)

  test('the items share one tab stop: Tab enters on the first, and comes back to the last focused', async function () {
    await render(
      <template>
        <button id="before" data-test-before type="button">Before</button>
        <RovingFocusGroup
          @name="format"
          @orientation="horizontal"
          role="toolbar"
          aria-label="Format"
          as |group|
        >
          <group.Item @as="button" @tabStopId="bold" type="button">Bold</group.Item>
          <group.Item @as="button" @tabStopId="italic" type="button">Italic</group.Item>
          <group.Item @as="button" @tabStopId="underline" type="button">Underline</group.Item>
        </RovingFocusGroup>
        <button id="after" data-test-after type="button">After</button>
      </template>,
    )
    const toolbar = new RovingFocusGroupHarness('format')
    await toolbar.read('ids').should.eql(['bold', 'italic', 'underline'])
    await toolbar.read('orientation').should.equal('horizontal')
    await toolbar.attributeOf('element', 'data-slot').should.equal('roving-focus-group')
    // no item is in the tab order yet
    await toolbar.read('tabStop').should.be.null()
    // the group is, and passes focus on
    await toolbar.read('isGroupTabbable').should.be.true()
    for (const item of toolbar.items)
      await toolbar.attributeOf(item, 'data-orientation').should.equal('horizontal')

    await fixture('before').locate().focus()
    await tab()
    // Tab enters on the first item
    await toolbar.read('focused').should.equal('bold')
    await toolbar.read('tabStop').should.equal('bold')

    await toolbar.press('ArrowRight')
    await toolbar.press('ArrowRight')
    await toolbar.read('focused').should.equal('underline')
    // the tab stop follows focus
    await toolbar.read('tabStop').should.equal('underline')

    await tab()
    // Tab leaves the group
    await fixture('after').isFocusedAt().should.be.true()
    await tab({ shift: true })
    // and Shift+Tab comes back to the same item
    await toolbar.read('focused').should.equal('underline')
    await a11yAudit()
  })

  test('Shift+Tab leaves the group in one step', async function () {
    await render(
      <template>
        <button id="before" data-test-before type="button">Before</button>
        <RovingFocusGroup @name="list" role="toolbar" aria-label="List" as |group|>
          <group.Item @as="button" @tabStopId="a" type="button">A</group.Item>
          <group.Item @as="button" @tabStopId="b" type="button">B</group.Item>
        </RovingFocusGroup>
        <button id="after" data-test-after type="button">After</button>
      </template>,
    )
    const group = new RovingFocusGroupHarness('list')
    await group.focus('b')
    await tab({ shift: true })
    // not back to the group, which would send focus on to B
    await fixture('before').isFocusedAt().should.be.true()
    // the group is back in the tab order once focus has gone
    await group.read('isGroupTabbable').should.be.true()

    await tab()
    // and Tab returns to the tab stop
    await group.read('focused').should.equal('b')
    await a11yAudit()
  })

  test('horizontal: left and right move, Home and End jump, and it stops at the ends', async function () {
    await render(
      <template>
        <RovingFocusGroup
          @name="h"
          @orientation="horizontal"
          role="toolbar"
          aria-label="Horizontal"
          as |group|
        >
          <group.Item @as="button" @tabStopId="a" type="button">A</group.Item>
          <group.Item @as="button" @tabStopId="b" type="button">B</group.Item>
          <group.Item @as="button" @tabStopId="c" type="button">C</group.Item>
        </RovingFocusGroup>
      </template>,
    )
    const group = new RovingFocusGroupHarness('h')
    await group.focus('a')
    await group.press('ArrowRight')
    await group.read('focused').should.equal('b')
    await group.press('ArrowDown')
    // up and down do nothing across
    await group.read('focused').should.equal('b')
    await group.press('ArrowLeft')
    await group.read('focused').should.equal('a')
    await group.press('ArrowLeft')
    // without @loop, it stops at the first
    await group.read('focused').should.equal('a')
    await group.press('End')
    await group.read('focused').should.equal('c')
    await group.press('ArrowRight')
    // and at the last
    await group.read('focused').should.equal('c')
    await group.press('Home')
    await group.read('focused').should.equal('a')
    await group.press('PageDown')
    // PageDown goes to the last
    await group.read('focused').should.equal('c')
    await group.press('PageUp')
    // PageUp to the first
    await group.read('focused').should.equal('a')
    await group.press('ArrowRight', { shiftKey: true })
    // with a modifier key held, the arrows do nothing
    await group.read('focused').should.equal('a')
    await a11yAudit()
  })

  test('vertical, with @loop: up and down move, and wrap round', async function () {
    await render(
      <template>
        <RovingFocusGroup
          @name="v"
          @orientation="vertical"
          @loop={{true}}
          role="toolbar"
          aria-orientation="vertical"
          aria-label="Vertical"
          as |group|
        >
          <group.Item @as="button" @tabStopId="a" type="button">A</group.Item>
          <group.Item @as="button" @tabStopId="b" type="button">B</group.Item>
          <group.Item @as="button" @tabStopId="c" type="button">C</group.Item>
        </RovingFocusGroup>
      </template>,
    )
    const group = new RovingFocusGroupHarness('v')
    await group.focus('a')
    await group.press('ArrowDown')
    await group.read('focused').should.equal('b')
    await group.press('ArrowRight')
    // left and right do nothing
    await group.read('focused').should.equal('b')
    await group.press('ArrowUp')
    await group.press('ArrowUp')
    // up from the first wraps to the last
    await group.read('focused').should.equal('c')
    await group.press('ArrowDown')
    // down from the last wraps to the first
    await group.read('focused').should.equal('a')
    await a11yAudit()
  })

  test('with no orientation, every arrow moves', async function () {
    await render(
      <template>
        <RovingFocusGroup @name="both" role="toolbar" aria-label="Both" as |group|>
          <group.Item @as="button" @tabStopId="a" type="button">A</group.Item>
          <group.Item @as="button" @tabStopId="b" type="button">B</group.Item>
        </RovingFocusGroup>
      </template>,
    )
    const group = new RovingFocusGroupHarness('both')
    await group.read('orientation').should.be.undefined()
    await group.focus('a')
    await group.press('ArrowDown')
    await group.read('focused').should.equal('b')
    await group.press('ArrowLeft')
    await group.read('focused').should.equal('a')
    await group.press('ArrowRight')
    await group.read('focused').should.equal('b')
    await group.press('ArrowUp')
    await group.read('focused').should.equal('a')
    await a11yAudit()
  })

  test('right to left, the left arrow moves forward', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <RovingFocusGroup
            @name="rtl"
            @orientation="horizontal"
            role="toolbar"
            aria-label="Right to left"
            as |group|
          >
            <group.Item @as="button" @tabStopId="a" type="button">أ</group.Item>
            <group.Item @as="button" @tabStopId="b" type="button">ب</group.Item>
          </RovingFocusGroup>
        </DirectionProvider>
        <RovingFocusGroup
          @name="explicit"
          @orientation="horizontal"
          @dir="rtl"
          role="toolbar"
          aria-label="Explicit"
          as |group|
        >
          <group.Item @as="button" @tabStopId="a" type="button">A</group.Item>
          <group.Item @as="button" @tabStopId="b" type="button">B</group.Item>
        </RovingFocusGroup>
      </template>,
    )
    const rtl = new RovingFocusGroupHarness('rtl')
    await rtl.focus('a')
    await rtl.press('ArrowLeft')
    // from the document: dir="rtl" around it
    await rtl.read('focused').should.equal('b')
    await rtl.press('ArrowRight')
    await rtl.read('focused').should.equal('a')

    const explicit = new RovingFocusGroupHarness('explicit')
    await explicit.focus('a')
    await explicit.press('ArrowLeft')
    // from @dir
    await explicit.read('focused').should.equal('b')
    await a11yAudit()
  })

  test('items that can’t take focus are passed over, and Tab enters on the active item', async function () {
    await render(
      <template>
        <button id="before" data-test-before type="button">Before</button>
        <RovingFocusGroup
          @name="tabs"
          @orientation="horizontal"
          role="toolbar"
          aria-label="Tabs"
          as |group|
        >
          <group.Item @as="button" @tabStopId="one" type="button">One</group.Item>
          <group.Item
            @as="button"
            @tabStopId="two"
            @focusable={{false}}
            type="button"
            disabled
          >Two</group.Item>
          <group.Item @as="button" @tabStopId="three" @active={{true}} type="button">
            Three
          </group.Item>
        </RovingFocusGroup>
      </template>,
    )
    const group = new RovingFocusGroupHarness('tabs')
    await fixture('before').locate().focus()
    await tab()
    // the active item first, as a selected tab
    await group.read('focused').should.equal('three')
    await group.press('ArrowLeft')
    // the disabled item is passed over
    await group.read('focused').should.equal('one')
    await a11yAudit()
  })

  test('a group with nothing to focus is out of the tab order', async function () {
    class State {
      @tracked focusable = false
    }
    const state = new State()
    await render(
      <template>
        <RovingFocusGroup @name="empty" role="toolbar" aria-label="Empty" as |group|>
          <group.Item @as="button" @tabStopId="only" @focusable={{state.focusable}} type="button">
            Only
          </group.Item>
        </RovingFocusGroup>
      </template>,
    )
    const group = new RovingFocusGroupHarness('empty')
    await group.read('isGroupTabbable').should.be.false()
    state.focusable = true
    await settled()
    // until an item can take focus
    await group.read('isGroupTabbable').should.be.true()
    await a11yAudit()
  })

  test('the tab stop can be controlled, or start from a default', async function () {
    class State {
      @tracked current: string | null = 'b'
      changes: (string | null)[] = []
      change = (id: string | null) => this.changes.push(id)
    }
    const state = new State()
    await render(
      <template>
        <RovingFocusGroup
          @name="controlled"
          @currentTabStopId={{state.current}}
          @onCurrentTabStopIdChange={{state.change}}
          role="toolbar"
          aria-label="Controlled"
          as |group|
        >
          <group.Item @as="button" @tabStopId="a" type="button">A</group.Item>
          <group.Item @as="button" @tabStopId="b" type="button">B</group.Item>
        </RovingFocusGroup>
        <RovingFocusGroup
          @name="uncontrolled"
          @defaultCurrentTabStopId="b"
          role="toolbar"
          aria-label="Uncontrolled"
          as |group|
        >
          <group.Item @as="button" @tabStopId="a" type="button">A</group.Item>
          <group.Item @as="button" @tabStopId="b" type="button">B</group.Item>
        </RovingFocusGroup>
      </template>,
    )
    const controlled = new RovingFocusGroupHarness('controlled')
    await controlled.read('tabStop').should.equal('b')
    await controlled.focus('a')
    // focus asks for the new tab stop
    await the(state.changes).should.eql(['a'])
    // which waits for the caller
    await controlled.read('tabStop').should.equal('b')
    state.current = 'a'
    await settled()
    await controlled.read('tabStop').should.equal('a')

    const uncontrolled = new RovingFocusGroupHarness('uncontrolled')
    await uncontrolled.read('tabStop').should.equal('b')
    await uncontrolled.focus('a')
    await uncontrolled.read('tabStop').should.equal('a')
    await a11yAudit()
  })

  test('@onEntryFocus can keep focus on the group', async function () {
    const keep = (event: Event) => event.preventDefault()
    await render(
      <template>
        <button id="before" data-test-before type="button">Before</button>
        <RovingFocusGroup
          @name="kept"
          @onEntryFocus={{keep}}
          role="toolbar"
          aria-label="Kept"
          as |group|
        >
          <group.Item @as="button" @tabStopId="a" type="button">A</group.Item>
        </RovingFocusGroup>
      </template>,
    )
    const group = new RovingFocusGroupHarness('kept')
    await fixture('before').locate().focus()
    await tab()
    await group.isFocusedAt().should.be.true()
    await group.read('focused').should.be.null()
    await a11yAudit()
  })

  test('the yielded modifier makes any element an item, and items yield their tab stop state', async function () {
    await render(
      <template>
        <RovingFocusGroup @name="mixed" role="toolbar" aria-label="Mixed" as |group|>
          <group.Item @as="button" @tabStopId="first" type="button" as |state|>
            First
            <span id="first-state" data-test-first-state>{{if state.isCurrentTabStop "current"}}
              {{if state.hasTabStop "has"}}</span>
          </group.Item>
          <a id="own" href="#own" data-test-own {{group.item}}>Own link</a>
          <span id="current" data-test-current>{{group.currentTabStopId}}</span>
        </RovingFocusGroup>
      </template>,
    )
    const group = new RovingFocusGroupHarness('mixed')
    await fixture('own').attributeOf('element', 'tabindex').should.equal('-1')
    await fixture('first-state').textOf().should.equal('')

    await group.focus('first')
    await fixture('first-state').textOf().should.equal('current has')
    await group.press('ArrowRight')
    await fixture('own').isFocusedAt().should.be.true()
    await fixture('own').attributeOf('element', 'tabindex').should.equal('0')
    await fixture('first-state').textOf().should.equal('has')
    // an item without @tabStopId gets an id of its own
    await fixture('current')
      .textOf()
      .should.match(/^jn-\d+$/)
    await a11yAudit()
  })

  test('adopt() makes an element that has no modifier an item, and lets it go', async function () {
    const roving = new RovingFocus({ orientation: () => 'horizontal' })
    await render(
      <template>
        <div role="toolbar" aria-label="Adopt" {{roving.group}}>
          <button
            id="first"
            data-test-first
            type="button"
            {{roving.item tabStopId="first"}}
          >First</button>
          <button id="own" data-test-own type="button">Own</button>
          <button
            id="last"
            data-test-last
            type="button"
            {{roving.item tabStopId="last"}}
          >Last</button>
        </div>
      </template>,
    )
    const ownButton = fixture('own')
    const own = ownButton.element as HTMLButtonElement
    // a plain button is not an item
    await the(roving.isItem(own)).should.be.false()
    await the(roving.isItem(fixture('first').element)).should.be.true()
    const release = roving.adopt(own, { tabStopId: 'own' })
    await the(roving.isItem(own)).should.be.true()
    // it leaves the tab order
    await ownButton.attributeOf('element', 'tabindex').should.equal('-1')

    await fixture('first').locate().focus()
    await triggerKeyEvent(fixture('first').element, 'keydown', 'ArrowRight')
    // the arrows reach it, in document order
    await ownButton.isFocusedAt().should.be.true()
    await the(roving.currentTabStopId).should.equal('own')
    // it is the tab stop
    await ownButton.attributeOf('element', 'tabindex').should.equal('0')
    await triggerKeyEvent(own, 'keydown', 'ArrowRight')
    await fixture('last').isFocusedAt().should.be.true()
    // the tab stop moved on
    await ownButton.attributeOf('element', 'tabindex').should.equal('-1')

    own.disabled = true
    await triggerKeyEvent(fixture('last').element, 'keydown', 'ArrowLeft')
    // a disabled element is passed over
    await fixture('first').isFocusedAt().should.be.true()

    release()
    await the(roving.isItem(own)).should.be.false()
    // it gets its own tabindex back
    await ownButton.attributeOf('element', 'tabindex').should.be.null()
    await a11yAudit()
  })

  test('getFocusIntent reads a key as Radix does', async function () {
    await render(
      <template>
        <p data-test-keys>Keys only.</p>
      </template>,
    )
    const key = (k: string) => ({ key: k })
    await the(getFocusIntent(key('ArrowRight'), 'horizontal', 'ltr')).should.equal('next')
    await the(getFocusIntent(key('ArrowRight'), 'horizontal', 'rtl')).should.equal('prev')
    await the(getFocusIntent(key('ArrowDown'), 'horizontal', 'ltr')).should.be.undefined()
    await the(getFocusIntent(key('ArrowDown'), undefined, 'ltr')).should.equal('next')
    await the(getFocusIntent(key('ArrowLeft'), 'vertical', 'ltr')).should.be.undefined()
    await the(getFocusIntent(key('Home'), 'vertical', 'ltr')).should.equal('first')
    await the(getFocusIntent(key('PageDown'), 'vertical', 'ltr')).should.equal('last')
    await the(getFocusIntent(key('a'), undefined, 'ltr')).should.be.undefined()
    await fixture('keys').locate().should.not.be.absent()
    await a11yAudit()
  })
})

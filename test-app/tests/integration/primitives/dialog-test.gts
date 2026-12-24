import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled, waitUntil } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { fn } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { Dialog } from '@ember-joinery/primitives/dialog'
import { AlertDialog } from '@ember-joinery/primitives/alert-dialog'
import {
  AlertDialogHarness,
  DialogHarness,
  press,
  pressEscape,
  pressKey,
  pressOutside,
  tab,
  the,
} from '@ember-joinery/test-support'
import { DialogParts } from 'test-app/tests/helpers/harnesses/primitives/dialog'

/** A wheel turned over an element, as a user scrolling would; returns whether it was cancelled. */
function wheel(element: Element, deltaY: number): boolean {
  const event = new WheelEvent('wheel', { deltaY, bubbles: true, cancelable: true })
  element.dispatchEvent(event)
  return event.defaultPrevented
}

/** The test's own element with `data-test-<id>`, wherever it is rendered. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | primitives | dialog', function (hooks) {
  setupRenderingTest(hooks)

  test('closed, it renders its trigger and no box of its own', async function () {
    await render(
      <template>
        <Dialog @name="profile" as |d|>
          <d.Trigger>Edit profile</d.Trigger>
          <d.Overlay />
          <d.Content>
            <d.Title>Edit profile</d.Title>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts('profile')

    // no box
    await dialog.styleOf('element', 'display').should.equal('contents')
    await dialog.tagNameOf('trigger').should.equal('button')
    await dialog.attributeOf('trigger', 'type').should.equal('button')
    await dialog.attributeOf('trigger', 'aria-haspopup').should.equal('dialog')
    await dialog.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await dialog.attributeOf('trigger', 'data-state').should.equal('closed')
    await dialog.attributeOf('trigger', 'data-slot').should.equal('dialog-trigger')
    // nothing to control while closed
    await dialog.attributeOf('trigger', 'aria-controls').should.be.null()
    await dialog.read('isOpen').should.be.false()
    await dialog.read('content').should.be.null()
    await dialog.read('overlay').should.be.null()
    await a11yAudit()
  })

  test('the trigger opens it: in the top layer, named, described, and focused', async function () {
    await render(
      <template>
        <Dialog @name="profile" as |d|>
          <d.Trigger>Edit profile</d.Trigger>
          <d.Overlay />
          <d.Content>
            <d.Title>Edit profile</d.Title>
            <d.Description>Make changes to your profile here.</d.Description>
            <a href="#help">Help</a>
            <input aria-label="Name" value="Pedro Duarte" />
            <d.Close>Done</d.Close>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts('profile')
    await dialog.open()

    await dialog.read('isOpen').should.be.true()
    await dialog.attributeOf('trigger', 'aria-expanded').should.equal('true')
    await dialog.attributeOf('trigger', 'aria-controls').should.equal(dialog.content!.id)
    await dialog.attributeOf('content', 'role').should.equal('dialog')
    await dialog.attributeOf('content', 'data-state').should.equal('open')
    await dialog.attributeOf('content', 'data-slot').should.equal('dialog-content')
    await dialog.read('role').should.equal('dialog')
    await dialog.read('isModal').should.be.true()
    // named by its title
    await dialog.read('label').should.equal('Edit profile')
    await dialog.read('descriptionText').should.equal('Make changes to your profile here.')
    await dialog.tagNameOf('title').should.equal('h2')
    await dialog.attributeOf('title', 'data-slot').should.equal('dialog-title')
    await dialog.tagNameOf('description').should.equal('p')
    // the content is in the top layer
    await dialog.read('isInTopLayer').should.be.true()
    await dialog.attributeOf('overlay', 'data-state').should.equal('open')
    // so is the overlay
    await dialog.read('isOverlayOpen').should.be.true()
    // the overlay comes first, so the content shows above it
    await the(
      dialog.overlay!.compareDocumentPosition(dialog.content!) & Node.DOCUMENT_POSITION_FOLLOWING,
    ).should.equal(Node.DOCUMENT_POSITION_FOLLOWING)
    // focus moves to the first focusable element that is not a link
    await dialog.isFocusedAt('input').should.be.true()
    await dialog.read('hasFocus').should.be.true()
    await a11yAudit()
  })

  test('Escape closes it, and focus goes back to the trigger', async function () {
    await render(
      <template>
        <Dialog as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay />
          <d.Content>
            <d.Title>Title</d.Title>
            <button type="button">Inside</button>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.open()
    await dialog.read('hasFocus').should.be.true()

    await dialog.pressEscape()
    await dialog.read('isOpen').should.be.false()
    // the content is gone
    await dialog.read('content').should.be.null()
    await dialog.read('overlay').should.be.null()
    // focus is back on the trigger
    await dialog.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('a press on the overlay closes it; a press inside, or a right click, does not', async function () {
    await render(
      <template>
        <Dialog as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay />
          <d.Content>
            <d.Title>Title</d.Title>
            <p data-test-inside>Inside</p>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.open()

    await press(fixture('inside').element)
    // a press inside keeps it
    await dialog.read('isOpen').should.be.true()

    await dialog.pressOverlay({ button: 2, pointerType: 'mouse' })
    // a right click opens a menu, and keeps it
    await dialog.read('isOpen').should.be.true()

    await dialog.pressOutside()
    // a press on the overlay closes it
    await dialog.read('isOpen').should.be.false()
    await dialog.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('modal: Tab and Shift+Tab stay inside, going round', async function () {
    await render(
      <template>
        <button type="button" data-test-before>Before</button>
        <Dialog as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay />
          <d.Content>
            <d.Title>Title</d.Title>
            <button type="button" data-test-first>First</button>
            <button type="button" data-test-last>Last</button>
          </d.Content>
        </Dialog>
        <button type="button">After</button>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.open()
    const first = fixture('first').element
    const last = fixture('last').element
    await dialog.isFocusedAt(first).should.be.true()

    await tab()
    await dialog.isFocusedAt(last).should.be.true()
    await tab()
    // Tab from the last goes round to the first
    await dialog.isFocusedAt(first).should.be.true()
    await tab({ shift: true })
    // Shift+Tab from the first goes round to the last
    await dialog.isFocusedAt(last).should.be.true()

    // Focus can't leave another way (a script): the page behind is inert.
    fixture('before').element.focus()
    await settled()
    // focus is kept inside
    await dialog.read('hasFocus').should.be.true()
    await a11yAudit()
  })

  test('modal: the rest of the page is inert until it closes; live regions stay', async function () {
    await render(
      <template>
        <button type="button" data-test-outside>Outside</button>
        <div aria-live="polite" data-test-live>Saved</div>
        <Dialog as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay />
          <d.Content>
            <d.Title>Title</d.Title>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    const outside = fixture('outside').element
    await dialog.open()

    // the page behind is inert
    await dialog.attributeOf(outside, 'inert').should.equal('')
    await dialog.attributeOf('trigger', 'inert').should.not.be.null()
    // a live region is still heard
    await fixture('live').attributeOf('element', 'inert').should.be.null()
    await dialog.attributeOf('content', 'inert').should.be.null()
    await dialog.attributeOf('overlay', 'inert').should.be.null()
    await dialog.attributeOf('content', 'aria-modal').should.equal('true')
    await a11yAudit()

    await dialog.close()
    // all back
    await dialog.attributeOf(outside, 'inert').should.be.null()
    await dialog.attributeOf(outside, 'data-inert-ed').should.be.null()
    await dialog.attributeOf('trigger', 'inert').should.be.null()
    await a11yAudit()
  })

  test('modal: the page does not scroll behind it, but its content does', async function () {
    await render(
      <template>
        <p data-test-page>Page</p>
        <Dialog as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay />
          <d.Content>
            <d.Title>Title</d.Title>
            <div data-test-scroller style="height: 50px; overflow-y: auto" tabindex="0">
              <div style="height: 500px">Long</div>
            </div>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    const body = document.body
    await dialog.open()

    await dialog.attributeOf(body, 'data-scroll-locked').should.equal('1')
    // no scrollbar
    await dialog.styleOf(body, 'overflow').should.equal('hidden')
    // the page does not scroll
    await the(wheel(fixture('page').element, 100)).should.be.true()
    // nor does the overlay
    await the(wheel(dialog.overlay!, 100)).should.be.true()
    const scroller = fixture('scroller').element
    // the content scrolls
    await the(wheel(scroller, 100)).should.be.false()
    // but not past its top, onto the page
    await the(wheel(scroller, -100)).should.be.true()
    await a11yAudit()

    await dialog.close()
    await dialog.attributeOf(body, 'data-scroll-locked').should.be.null()
    // the page scrolls again
    await dialog.styleOf(body, 'overflow').should.not.equal('hidden')
    await the(wheel(fixture('page').element, 100)).should.be.false()
    await a11yAudit()
  })

  test('uncontrolled, it can start open with @defaultOpen', async function () {
    await render(
      <template>
        <Dialog @defaultOpen={{true}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content><d.Title>Title</d.Title></d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.read('isOpen').should.be.true()
    await dialog.read('isInTopLayer').should.be.true()
    await dialog.pressEscape()
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('controlled: @open decides, and @onOpenChange hears what it asks for', async function () {
    class State {
      @tracked open = false
      changes: boolean[] = []
      change = (open: boolean) => this.changes.push(open)
      set = (open: boolean) => {
        this.changes.push(open)
        this.open = open
      }
    }
    const state = new State()
    await render(
      <template>
        <Dialog @name="ignored" @open={{false}} @onOpenChange={{state.change}} as |d|>
          <d.Trigger>Ignored</d.Trigger>
          <d.Content><d.Title>Title</d.Title></d.Content>
        </Dialog>
        <Dialog @name="followed" @open={{state.open}} @onOpenChange={{state.set}} as |d|>
          <d.Trigger>Followed</d.Trigger>
          <d.Content><d.Title>Title</d.Title></d.Content>
        </Dialog>
      </template>,
    )
    const ignored = new DialogParts('ignored')
    await ignored.locate('trigger').click()
    // it asked to open
    await the(state.changes).should.eql([true])
    // but stays as its caller says
    await ignored.read('isOpen').should.be.false()

    const followed = new DialogParts('followed')
    await followed.open()
    await followed.read('isOpen').should.be.true()
    await followed.pressEscape()
    await the(state.open).should.be.false()
    await followed.read('isOpen').should.be.false()

    state.open = true
    await settled()
    // the caller can open it
    await followed.read('isOpen').should.be.true()
    await followed.read('hasFocus').should.be.true()
    state.open = false
    await settled()
    // and close it
    await followed.read('content').should.be.null()
    await the(state.changes).should.eql([true, true, false])
    await a11yAudit()
  })

  test('it yields its state, open() and setOpen()', async function () {
    await render(
      <template>
        <Dialog @name="settings" as |d|>
          <span data-test-state>{{if d.isOpen "open" "closed"}}</span>
          <button type="button" data-test-open {{on "click" d.open}}>Open it</button>
          <d.Content>
            <d.Title>Settings</d.Title>
            <button type="button" data-test-close {{on "click" (fn d.setOpen false)}}>Done</button>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts('settings')
    await fixture('state').textOf().should.equal('closed')
    await fixture('open').locate().click()
    // open() opened it, with no trigger
    await dialog.read('isOpen').should.be.true()
    await fixture('state').textOf().should.equal('open')
    await fixture('close').locate().click()
    await dialog.read('isOpen').should.be.false()
    // focus goes back where it was
    await fixture('open').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('your own elements: @as, and the trigger and close modifiers', async function () {
    await render(
      <template>
        <Dialog as |d|>
          <button {{d.trigger}} class="mine">Mine</button>
          <d.Content @as="section">
            <d.Title @as="h3">Title</d.Title>
            <d.Description @as="div">Description</d.Description>
            <d.Close @as="a" href="#closed">Close link</d.Close>
            <button {{d.close}} data-test-own-close>Own close</button>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.classesOf('trigger').should.include('mine')
    // a button of your own gets type="button", as in Radix
    await dialog.attributeOf('trigger', 'type').should.equal('button')
    await dialog.open()
    await dialog.tagNameOf('content').should.equal('section')
    await dialog.tagNameOf('title').should.equal('h3')
    await dialog.tagNameOf('description').should.equal('div')
    await dialog.read('label').should.equal('Title')
    const own = fixture('own-close').element
    await dialog.attributeOf(own, 'type').should.equal('button')
    await dialog.attributeOf(own, 'data-slot').should.equal('dialog-close')
    await dialog.locate(own).click()
    // the close modifier closed it
    await dialog.read('isOpen').should.be.false()

    await dialog.open()
    await dialog.locate('link').click()
    // so did the Close part as a link
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('non-modal: no overlay, no trap, the page stays usable, and a press outside closes it', async function () {
    await render(
      <template>
        <button type="button" data-test-outside>Outside</button>
        <Dialog @modal={{false}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay />
          <d.Content>
            <d.Title>Title</d.Title>
            <button type="button">Inside</button>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    const outside = fixture('outside').element
    await dialog.open()

    await dialog.read('isModal').should.be.false()
    await dialog.attributeOf('content', 'aria-modal').should.be.null()
    // a non-modal dialog has no overlay
    await dialog.read('overlay').should.be.null()
    await dialog.read('isInTopLayer').should.be.true()
    await dialog.attributeOf(outside, 'inert').should.be.null()
    await dialog.attributeOf(document.body, 'data-scroll-locked').should.be.null()
    // focus still moves in
    await dialog.read('hasFocus').should.be.true()
    await a11yAudit()

    await press(dialog.trigger)
    // a press on the trigger toggles it closed
    await dialog.read('isOpen').should.be.false()
    await dialog.isFocusedAt('trigger').should.be.true()

    await dialog.open()
    await press(outside)
    // a press outside closes it
    await dialog.read('isOpen').should.be.false()
    // focus stays where the user put it
    await dialog.isFocusedAt(outside).should.be.true()
    await a11yAudit()
  })

  test('non-modal: focus moving outside closes it', async function () {
    await render(
      <template>
        <Dialog @modal={{false}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content>
            <d.Title>Title</d.Title>
            <button type="button" data-test-last>Last</button>
          </d.Content>
        </Dialog>
        <button type="button" data-test-after>After</button>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.open()
    await pressKey('Escape')
    // Escape closes a non-modal one too
    await dialog.read('isOpen').should.be.false()

    await dialog.open()
    fixture('after').element.focus()
    await settled()
    // focus went outside
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the content can keep itself open', async function () {
    const keep = (event: Event) => event.preventDefault()
    await render(
      <template>
        <Dialog as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay />
          <d.Content @onEscapeKeyDown={{keep}} @onPointerDownOutside={{keep}}>
            <d.Title>Title</d.Title>
            <d.Close>Close</d.Close>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.open()
    await dialog.pressEscape()
    // Escape was cancelled
    await dialog.read('isOpen').should.be.true()
    await dialog.pressOutside()
    // the press outside was cancelled
    await dialog.read('isOpen').should.be.true()
    await dialog.locate('button').click()
    // its Close still closes it
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('focus can go elsewhere when it opens and closes', async function () {
    let focusedOnOpen = false
    const intoName = (event: Event) => {
      event.preventDefault()
      fixture('name').element.focus()
      focusedOnOpen = true
    }
    const toAfter = (event: Event) => {
      event.preventDefault()
      fixture('after').element.focus()
    }
    await render(
      <template>
        <Dialog as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content @onOpenAutoFocus={{intoName}} @onCloseAutoFocus={{toAfter}}>
            <d.Title>Title</d.Title>
            <button type="button">First</button>
            <input aria-label="Name" data-test-name />
          </d.Content>
        </Dialog>
        <button type="button" data-test-after>After</button>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.open()
    await the(focusedOnOpen).should.be.true()
    await fixture('name').isFocusedAt().should.be.true()
    await dialog.pressEscape()
    await fixture('after').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('it waits for its exit animation before it goes', async function () {
    await render(
      <template>
        <style>
          @keyframes fx-dialog-out {
            to {
              opacity: 0;
            }
          }
          .fx-animated[data-state="closed"] {
            animation: fx-dialog-out 150ms;
          }
        </style>
        <Dialog as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay class="fx-animated" />
          <d.Content class="fx-animated">
            <d.Title>Title</d.Title>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.open()
    const content = dialog.content!

    void pressEscape(content)
    await waitUntil(() => content.getAttribute('data-state') === 'closed')
    // closed at once
    await dialog.read('isOpen').should.be.false()
    // but still there while it animates out
    await the(content.isConnected).should.be.true()
    // and still above the page
    await dialog.read('isInTopLayer').should.be.true()

    await settled()
    // gone once the animation ended
    await the(content.isConnected).should.be.false()
    await dialog.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('nested dialogs: Escape closes the top one only, and focus steps back', async function () {
    await render(
      <template>
        <Dialog @name="outer" as |outer|>
          <outer.Trigger>Settings</outer.Trigger>
          <outer.Overlay />
          <outer.Content>
            <outer.Title>Settings</outer.Title>
            <Dialog @name="inner" as |inner|>
              <inner.Trigger>Advanced</inner.Trigger>
              <inner.Overlay />
              <inner.Content>
                <inner.Title>Advanced</inner.Title>
                <button type="button">Reset</button>
              </inner.Content>
            </Dialog>
          </outer.Content>
        </Dialog>
      </template>,
    )
    const outer = new DialogParts('outer')
    const inner = new DialogParts({ name: 'inner', within: outer })
    await outer.open()
    await inner.open()
    await inner.read('hasFocus').should.be.true()
    // the outer dialog is inert behind it
    await inner.attributeOf('trigger', 'inert').should.equal('')
    await a11yAudit()

    await pressEscape()
    // the inner one closed
    await inner.read('isOpen').should.be.false()
    // the outer one stayed
    await outer.read('isOpen').should.be.true()
    await inner.isFocusedAt('trigger').should.be.true()
    await inner.attributeOf('trigger', 'inert').should.be.null()

    await pressEscape()
    await outer.read('isOpen').should.be.false()
    await outer.isFocusedAt('trigger').should.be.true()
    await inner.attributeOf(document.body, 'data-scroll-locked').should.be.null()
    await a11yAudit()
  })

  test('a <form method="dialog"> closes it, and @onClose hears the returnValue', async function () {
    const closes: string[] = []
    const onClose = (value: string) => closes.push(value)
    await render(
      <template>
        <Dialog @onClose={{onClose}} as |d|>
          <d.Trigger>Choose</d.Trigger>
          <d.Content>
            <d.Title>Pick a plan</d.Title>
            <form method="dialog">
              <button type="submit" value="free">Free</button>
              <button type="submit" value="pro">Pro</button>
            </form>
          </d.Content>
          <output data-test-value>{{d.returnValue}}</output>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.open()
    await dialog.locate(dialog.submitter('pro')).click()
    // submitting the form closed it
    await dialog.read('isOpen').should.be.false()
    await the(closes).should.eql(['pro'])
    await fixture('value').textOf().should.equal('pro')

    await dialog.open()
    // it starts empty each time it opens
    await fixture('value').textOf().should.equal('')
    await dialog.pressEscape()
    // Escape closes with no value
    await the(closes).should.eql(['pro', ''])
    await a11yAudit()
  })

  test('controlled, @onClose and the returnValue follow @open, not what it asks for', async function () {
    class State {
      @tracked open = true
      /** Whether the caller lets it close, or open. */
      @tracked allow = false
      set = (open: boolean) => {
        if (this.allow) this.open = open
      }
    }
    const state = new State()
    const closes: string[] = []
    const onClose = (value: string) => closes.push(value)
    await render(
      <template>
        <Dialog @open={{state.open}} @onOpenChange={{state.set}} @onClose={{onClose}} as |d|>
          <d.Trigger>Choose</d.Trigger>
          <d.Content>
            <d.Title>Pick a plan</d.Title>
            <form method="dialog">
              <button type="submit" value="pro">Pro</button>
            </form>
          </d.Content>
          <output data-test-value>{{d.returnValue}}</output>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.pressEscape()
    // the caller kept it open
    await dialog.read('isOpen').should.be.true()
    // so it did not close
    await the(closes).should.eql([])

    state.allow = true
    await dialog.locate(dialog.submitter('pro')).click()
    await dialog.read('isOpen').should.be.false()
    await the(closes).should.eql(['pro'])

    state.allow = false
    await dialog.locate('trigger').click()
    // the caller kept it closed
    await dialog.read('isOpen').should.be.false()
    // so the returnValue stays
    await fixture('value').textOf().should.equal('pro')
    await a11yAudit()
  })

  test('the harness: one pointed at another component says so', async function (assert) {
    await render(
      <template>
        <AlertDialog @name="delete" as |a|>
          <a.Trigger>Delete</a.Trigger>
        </AlertDialog>
      </template>,
    )
    assert.throws(
      () => new DialogHarness('delete').element,
      /the component named "delete" is a "alert-dialog"; this harness drives "dialog"/,
    )
    await new AlertDialogHarness('delete').read('exists').should.be.true()
    await new DialogHarness('missing').read('exists').should.be.false()
    await a11yAudit()
  })
})

module('Integration | primitives | alert-dialog', function (hooks) {
  setupRenderingTest(hooks)

  test('modal, with the alertdialog role, and focus on Cancel', async function () {
    await render(
      <template>
        <AlertDialog @name="delete" as |a|>
          <a.Trigger>Delete account</a.Trigger>
          <a.Overlay />
          <a.Content>
            <a.Title>Are you absolutely sure?</a.Title>
            <a.Description>This action cannot be undone.</a.Description>
            <a.Action>Continue</a.Action>
            <a.Cancel>Cancel</a.Cancel>
          </a.Content>
        </AlertDialog>
      </template>,
    )
    const alert = new AlertDialogHarness('delete')
    await alert.attributeOf('trigger', 'data-slot').should.equal('alert-dialog-trigger')
    await alert.open()

    await alert.read('role').should.equal('alertdialog')
    await alert.read('isModal').should.be.true()
    await alert.read('label').should.equal('Are you absolutely sure?')
    await alert.read('descriptionText').should.equal('This action cannot be undone.')
    await alert.attributeOf('content', 'data-slot').should.equal('alert-dialog-content')
    await alert.attributeOf('overlay', 'data-slot').should.equal('alert-dialog-overlay')
    // Cancel, the safe choice, has focus
    await alert.isFocusedAt('cancelButton').should.be.true()
    await alert.attributeOf('cancelButton', 'data-slot').should.equal('alert-dialog-cancel')
    await alert.attributeOf('actionButton', 'data-slot').should.equal('alert-dialog-action')
    await alert.attributeOf('actionButton', 'type').should.equal('button')
    await a11yAudit()
  })

  test('a press outside does not close it; Escape, Cancel and Action do', async function () {
    let deleted = 0
    const remove = () => deleted++
    await render(
      <template>
        <AlertDialog as |a|>
          <a.Trigger>Delete</a.Trigger>
          <a.Overlay />
          <a.Content>
            <a.Title>Delete?</a.Title>
            <a.Description>It cannot be undone.</a.Description>
            <a.Cancel>Cancel</a.Cancel>
            <button {{a.action}} {{on "click" remove}}>Delete</button>
          </a.Content>
        </AlertDialog>
      </template>,
    )
    const alert = new AlertDialogHarness()
    await alert.open()

    await alert.pressOutside()
    // a press on the overlay keeps it
    await alert.read('isOpen').should.be.true()
    await pressOutside()
    // and anywhere outside
    await alert.read('isOpen').should.be.true()

    await alert.pressEscape()
    // Escape closes it
    await alert.read('isOpen').should.be.false()
    await alert.isFocusedAt('trigger').should.be.true()

    await alert.open()
    await alert.cancel()
    // Cancel closes it
    await alert.read('isOpen').should.be.false()
    await the(deleted).should.equal(0)

    await alert.open()
    await alert.confirm()
    // the action closes it
    await alert.read('isOpen').should.be.false()
    // and the action's own listener ran
    await the(deleted).should.equal(1)
    await a11yAudit()
  })

  test('the harness closes it with Cancel', async function () {
    await render(
      <template>
        <AlertDialog as |a|>
          <a.Trigger>Delete</a.Trigger>
          <a.Content>
            <a.Title>Delete?</a.Title>
            <a.Description>It cannot be undone.</a.Description>
            <a.Cancel>Cancel</a.Cancel>
          </a.Content>
        </AlertDialog>
      </template>,
    )
    const alert = new AlertDialogHarness()
    await alert.open()
    await alert.close()
    await alert.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

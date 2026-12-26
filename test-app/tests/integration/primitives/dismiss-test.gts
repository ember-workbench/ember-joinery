import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  dismissableBranch,
  dismissableLayers,
  registerDismissable,
} from '@ember-joinery/primitives/dismiss'
import type { DismissReason } from '@ember-joinery/primitives/dismiss'
import { Portal } from '@ember-joinery/primitives/portal'
import { press, pressEscape, pressOutside, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import {
  FxLayeredPopover,
  FxLayeredPopoverHarness,
} from 'test-app/tests/fixtures/primitives/layered-popover'
import { Page, Outer, Inner } from 'test-app/tests/helpers/harnesses/primitives/dismiss'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** Two popovers, the inner one opened from inside the outer one's content. */
const Nested = <template>
  <FxLayeredPopover @name="outer" as |outer|>
    <outer.Trigger>Outer</outer.Trigger>
    <outer.Content>
      <p data-test-outer-text>Outer content</p>
      <FxLayeredPopover @name="inner" as |inner|>
        <inner.Trigger>Inner</inner.Trigger>
        <inner.Content><p data-test-inner-text>Inner content</p></inner.Content>
      </FxLayeredPopover>
    </outer.Content>
  </FxLayeredPopover>
</template>

module('Integration | primitives | dismiss', function (hooks) {
  setupRenderingTest(hooks)

  test('Escape closes the top layer and cancels the keydown', async function () {
    const reasons: DismissReason[] = []
    const onDismiss = (reason: DismissReason) => reasons.push(reason)
    await render(
      <template>
        <FxLayeredPopover @onDismiss={{onDismiss}} as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content>Hello</p.Content>
        </FxLayeredPopover>
      </template>,
    )
    const popover = new FxLayeredPopoverHarness()
    await popover.open()
    await popover.read('isOpen').should.be.true()

    let prevented: boolean | undefined
    const listen = (event: KeyboardEvent) => (prevented = event.defaultPrevented)
    document.addEventListener('keydown', listen)
    await pressEscape(popover.trigger)
    document.removeEventListener('keydown', listen)

    await popover.read('isOpen').should.be.false()
    await popover.read('content').should.be.null()
    await the(reasons).should.eql(['escape-key'])
    // so a <dialog> or popover underneath stays open
    await the(prevented).should.be.true()
    // the stack is empty again
    await the(dismissableLayers()).should.eql([])
    await a11yAudit()
  })

  test('Escape closes only the top layer, one at a time', async function () {
    await render(Nested)
    const outer = new Outer()
    const inner = new Inner()
    await outer.open()
    await inner.open()
    const layers = dismissableLayers()
    // inner on top
    await the(layers).should.have.length(2)
    await the(layers[0]).should.equal(outer.content!)
    await the(layers[1]).should.equal(inner.content!)

    await pressEscape(inner.trigger)
    // the inner layer closed
    await inner.read('isOpen').should.be.false()
    // the outer one stayed
    await outer.read('isOpen').should.be.true()

    await pressEscape(outer.trigger)
    await outer.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the stack orders layers that open together by nesting', async function () {
    // A nested element's modifiers install before its parent's.
    await render(
      <template>
        <FxLayeredPopover @name="outer" @defaultOpen={{true}} as |outer|>
          <outer.Trigger>Outer</outer.Trigger>
          <outer.Content>
            <FxLayeredPopover @name="inner" @defaultOpen={{true}} as |inner|>
              <inner.Trigger>Inner</inner.Trigger>
              <inner.Content>Inner content</inner.Content>
            </FxLayeredPopover>
          </outer.Content>
        </FxLayeredPopover>
      </template>,
    )
    const outer = new Outer()
    const inner = new Inner()
    const layers = dismissableLayers()
    await the(layers).should.have.length(2)
    await the(layers[0]).should.equal(outer.content!)
    await the(layers[1]).should.equal(inner.content!)

    await pressEscape(inner.content!)
    await inner.read('isOpen').should.be.false()
    await outer.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('onEscapeKeyDown can keep the layer, and nothing under it closes', async function () {
    const keep = (event: KeyboardEvent) => event.preventDefault()
    await render(
      <template>
        <FxLayeredPopover @name="outer" as |outer|>
          <outer.Trigger>Outer</outer.Trigger>
          <outer.Content>
            <FxLayeredPopover @name="inner" @onEscapeKeyDown={{keep}} as |inner|>
              <inner.Trigger>Inner</inner.Trigger>
              <inner.Content>Inner content</inner.Content>
            </FxLayeredPopover>
          </outer.Content>
        </FxLayeredPopover>
      </template>,
    )
    const outer = new Outer()
    const inner = new Inner()
    await outer.open()
    await inner.open()

    await pressEscape(inner.trigger)
    // kept
    await inner.read('isOpen').should.be.true()
    // the layer below never heard it
    await outer.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('a press outside closes it; a press inside or on the trigger does not', async function () {
    const reasons: DismissReason[] = []
    const onDismiss = (reason: DismissReason) => reasons.push(reason)
    await render(
      <template>
        <button type="button" data-test-elsewhere>Elsewhere</button>
        <FxLayeredPopover @onDismiss={{onDismiss}} as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content><button type="button" data-test-inside>Inside</button></p.Content>
        </FxLayeredPopover>
      </template>,
    )
    const popover = new FxLayeredPopoverHarness()
    await popover.open()

    await press(fixture('inside').element)
    // a press inside keeps it
    await popover.read('isOpen').should.be.true()

    // The trigger counts as inside, so the press toggles it closed, and nothing reopens it.
    await press(popover.trigger)
    // the trigger closes it
    await popover.read('isOpen').should.be.false()
    // by toggling, not by dismissing
    await the(reasons).should.eql([])

    await popover.open()
    await pressOutside(fixture('elsewhere').element)
    // a press outside closes it
    await popover.read('isOpen').should.be.false()
    await the(reasons).should.eql(['pointer-outside'])
    await a11yAudit()
  })

  test('a nested layer counts as inside the one it is in', async function () {
    await render(Nested)
    const outer = new Outer()
    const inner = new Inner()
    await outer.open()
    await inner.open()

    await press(fixture('inner-text').element)
    await inner.read('isOpen').should.be.true()
    // a press in the inner layer is inside the outer one
    await outer.read('isOpen').should.be.true()

    await press(fixture('outer-text').element)
    // a press in the outer layer closes the inner one
    await inner.read('isOpen').should.be.false()
    await outer.read('isOpen').should.be.true()

    await inner.open()
    await pressOutside()
    // a press outside both closes both
    await outer.read('isOpen').should.be.false()
    // the inner one with it
    await inner.read('exists').should.be.false()
    await a11yAudit()
  })

  test('a nested layer rendered elsewhere still counts, through its trigger', async function () {
    await render(
      <template>
        <FxLayeredPopover @name="outer" as |outer|>
          <outer.Trigger>Outer</outer.Trigger>
          <outer.Content>
            <FxLayeredPopover @name="inner" as |inner|>
              <inner.Trigger>Inner</inner.Trigger>
              <Portal>
                <inner.Content><p data-test-inner-text>Inner content</p></inner.Content>
              </Portal>
            </FxLayeredPopover>
          </outer.Content>
        </FxLayeredPopover>
      </template>,
    )
    const outer = new Outer()
    const inner = new Inner()
    await outer.open()
    await inner.open()
    // rendered at the end of body
    await the(inner.content!.parentElement).should.equal(document.body)

    await press(fixture('inner-text').element)
    // still inside the outer layer
    await outer.read('isOpen').should.be.true()
    await inner.read('isOpen').should.be.true()

    await pressEscape(inner.content!)
    await inner.read('isOpen').should.be.false()
    await outer.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('onPointerDownOutside can keep the layer', async function () {
    const keep = (event: Event) => event.preventDefault()
    await render(
      <template>
        <FxLayeredPopover @onPointerDownOutside={{keep}} as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content>Hello</p.Content>
        </FxLayeredPopover>
      </template>,
    )
    const popover = new FxLayeredPopoverHarness()
    await popover.open()
    await pressOutside()
    await popover.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('focus moving outside closes it; into a nested layer does not', async function () {
    const reasons: DismissReason[] = []
    const onDismiss = (reason: DismissReason) => reasons.push(reason)
    await render(
      <template>
        <button type="button" data-test-elsewhere>Elsewhere</button>
        <FxLayeredPopover @name="outer" @onDismiss={{onDismiss}} as |outer|>
          <outer.Trigger>Outer</outer.Trigger>
          <outer.Content>
            <FxLayeredPopover @name="inner" as |inner|>
              <inner.Trigger>Inner</inner.Trigger>
              <inner.Content><button type="button" data-test-deep>Deep</button></inner.Content>
            </FxLayeredPopover>
          </outer.Content>
        </FxLayeredPopover>
      </template>,
    )
    const outer = new Outer()
    const inner = new Inner()
    await outer.open()
    await inner.open()

    await fixture('deep').locate().focus()
    // focus in a nested layer is inside
    await outer.read('isOpen').should.be.true()

    await fixture('elsewhere').locate().focus()
    await outer.read('isOpen').should.be.false()
    // the inner one closed with it
    await inner.read('exists').should.be.false()
    await the(reasons).should.eql(['focus-outside'])
    await a11yAudit()
  })

  test('a modal layer turns pointers outside it off', async function () {
    await render(
      <template>
        <FxLayeredPopover @name="outer" as |outer|>
          <outer.Trigger>Outer</outer.Trigger>
          <outer.Content>
            <p data-test-outer-text>Outer content</p>
            <FxLayeredPopover @name="inner" @modal={{true}} as |inner|>
              <inner.Trigger>Inner</inner.Trigger>
              <inner.Content>Inner content</inner.Content>
            </FxLayeredPopover>
          </outer.Content>
        </FxLayeredPopover>
      </template>,
    )
    const outer = new Outer()
    const inner = new Inner()
    const before = document.body.style.pointerEvents
    await outer.open()
    await inner.open()

    // the page ignores the pointer
    await the(document.body.style.pointerEvents).should.equal('none')
    // the modal layer takes it
    await the(inner.content!.style.pointerEvents).should.equal('auto')
    // the layer below does not
    await the(outer.content!.style.pointerEvents).should.equal('none')

    await pressOutside()
    // the modal layer closes
    await inner.read('isOpen').should.be.false()
    // the layer below it never heard the press
    await outer.read('isOpen').should.be.true()
    // put back
    await the(document.body.style.pointerEvents).should.equal(before)
    // put back
    await the(outer.content!.style.pointerEvents).should.equal('')
    await a11yAudit()
  })

  test('the last modal layer puts back the pointer-events that each element had', async function () {
    await render(
      <template>
        <div data-test-first style="pointer-events: all">First</div>
        <div data-test-second>Second</div>
        <div data-test-third>Third</div>
      </template>,
    )
    const style = (id: string) => fixture(id).element.style.pointerEvents
    const { body } = document
    const before = body.style.pointerEvents
    body.style.pointerEvents = 'visible'
    try {
      const first = registerDismissable(fixture('first').element)
      const second = registerDismissable(fixture('second').element, {
        disableOutsidePointerEvents: true,
      })
      const third = registerDismissable(fixture('third').element, {
        disableOutsidePointerEvents: true,
      })
      await the([body.style.pointerEvents, style('first')]).should.deep.equal(['none', 'none'])
      await the([style('second'), style('third')]).should.deep.equal(['none', 'auto'])
      third.remove()
      await the([body.style.pointerEvents, style('first')]).should.deep.equal(['none', 'none'])
      await the([style('second'), style('third')]).should.deep.equal(['auto', ''])
      second.remove()
      await the([body.style.pointerEvents, style('first')]).should.deep.equal(['visible', 'all'])
      await the(style('second')).should.equal('')
      first.remove()
    } finally {
      body.style.pointerEvents = before
    }
    await a11yAudit()
  })

  test('events from before the layer opened are ignored', async function () {
    await render(
      <template>
        <FxLayeredPopover as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content>Hello</p.Content>
        </FxLayeredPopover>
      </template>,
    )
    const popover = new FxLayeredPopoverHarness()
    // Made before the popover opens, as the press that opens a layer is.
    const early = new PointerEvent('pointerdown', { bubbles: true, pointerType: 'mouse' })
    await popover.open()
    document.body.dispatchEvent(early)
    await settled()
    await popover.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('a touch outside waits for its click', async function () {
    await render(
      <template>
        <FxLayeredPopover as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content>Hello</p.Content>
        </FxLayeredPopover>
      </template>,
    )
    const popover = new FxLayeredPopoverHarness()
    await popover.open()

    await new Page().touchDown()
    // a finger going down to scroll closes nothing
    await popover.read('isOpen').should.be.true()

    await pressOutside(undefined, { pointerType: 'touch' })
    // a tap does
    await popover.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a branch counts as inside every layer', async function () {
    await render(
      <template>
        <ol {{dismissableBranch}}><li data-test-toast>A toast</li></ol>
        <FxLayeredPopover as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content>Hello</p.Content>
        </FxLayeredPopover>
      </template>,
    )
    const popover = new FxLayeredPopoverHarness()
    await popover.open()
    await press(fixture('toast').element)
    await popover.read('isOpen').should.be.true()
    await a11yAudit()
  })
})

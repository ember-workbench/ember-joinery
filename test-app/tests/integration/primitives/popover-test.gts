import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { fn, hash } from '@ember/helper'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  anchorMode,
  isAnchorFallbackForced,
  supportsAnchorPositioning,
} from '@ember-joinery/primitives/anchor'
import { Popover } from '@ember-joinery/primitives/popover'
import { isScrollLocked } from '@ember-joinery/primitives/scroll-lock'
import {
  placementOf,
  pressOutside,
  setupAnchorFallback,
  tab,
  the,
  type TestHooks,
} from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { PopoverWith } from 'test-app/tests/helpers/harnesses/primitives/popover'

/** Fixed sizes, and none of the browser's popover border or padding, so edges line up. */
const Styles = <template>
  <style>
    .po-stage {
      position: fixed;
      top: 200px;
      left: 300px;
    }
    .po-trigger {
      width: 60px;
      height: 20px;
      padding: 0;
      border: 0;
    }
    .po-content {
      width: 100px;
      height: 40px;
      padding: 0;
      border: 0;
      overflow: visible;
    }
  </style>
</template>

class State {
  @tracked open = false
  changes: boolean[] = []
  setOpen = (open: boolean) => {
    this.changes.push(open)
    this.open = open
  }
}

const rect = (element: Element) => element.getBoundingClientRect()

/** How far apart two lengths are: `await offBy(a, b).should.not.be.above(1)` for “about equal”. */
const offBy = (actual: number, expected: number) => the(Math.abs(actual - expected))

/** Placement, in both ways of anchoring: each module runs these. */
function placementTests(hooks: TestHooks) {
  void hooks

  test('it places the content below its trigger by default, centred and touching it', async function () {
    await render(
      <template>
        <Styles />
        <div class="po-stage">
          <Popover @defaultOpen={{true}} as |p|>
            <p.Trigger class="po-trigger">Open</p.Trigger>
            <p.Content class="po-content">Content</p.Content>
          </Popover>
        </div>
      </template>,
    )
    const popover = new PopoverWith()
    const t = rect(popover.trigger)
    const c = rect(popover.content!)
    // below, with no offset (Radix’s default)
    await offBy(c.top, t.bottom).should.not.be.above(1)
    // centred
    await offBy(c.left + c.width / 2, t.left + t.width / 2).should.not.be.above(1)
    await the(placementOf(popover.content!)).should.eql({ side: 'bottom', align: 'center' })
    await a11yAudit()
  })

  test('its content sees Radix Popper’s own custom properties: the anchor’s size, its room, its origin', async function () {
    await render(
      <template>
        <Styles />
        <style>
          .po-probe {
            width: var(--radix-popper-anchor-width);
            height: var(--radix-popper-anchor-height);
            max-width: var(--radix-popper-available-width);
            max-height: var(--radix-popper-available-height);
          }
        </style>
        <div class="po-stage">
          <Popover @defaultOpen={{true}} as |p|>
            <p.Trigger class="po-trigger">Open</p.Trigger>
            <p.Content class="po-content" aria-label="Content">
              <div class="po-probe"></div>
            </p.Content>
          </Popover>
        </div>
      </template>,
    )
    const popover = new PopoverWith()
    const content = popover.content!
    for (const name of ['transform-origin', 'available-width', 'available-height']) {
      // --radix-popper-<name>
      await the(content.style.getPropertyValue(`--radix-popper-${name}`)).should.equal(
        `var(--jn-anchor-${name})`,
      )
    }
    for (const name of ['width', 'height']) {
      // --radix-popper-anchor-<name>
      await the(content.style.getPropertyValue(`--radix-popper-anchor-${name}`)).should.equal(
        `var(--jn-anchor-${name})`,
      )
    }
    const probe = popover.probe!
    const t = await popover.boxOf('trigger')
    const box = await popover.boxOf(probe)
    // w-(--radix-popper-anchor-width): as wide as the trigger
    await offBy(box.width, t.width).should.not.be.above(1)
    // and as tall
    await offBy(box.height, t.height).should.not.be.above(1)
    // the room it has, across
    await popover.styleOf(probe, 'max-width').should.not.equal('none')
    // and down
    await popover.styleOf(probe, 'max-height').should.not.equal('none')
    const origin = (await popover.styleOf('content', '--radix-popper-transform-origin')).trim()
    // the origin its animations grow from
    await the(Boolean(origin)).should.be.true()
    // the same as the popover’s own
    await the(origin).should.equal(
      (await popover.styleOf('content', '--radix-popover-content-transform-origin')).trim(),
    )
    await a11yAudit()
  })

  test('@side, @align and @sideOffset place it', async function () {
    await render(
      <template>
        <Styles />
        <div class="po-stage">
          <Popover @defaultOpen={{true}} as |p|>
            <p.Trigger class="po-trigger">Right</p.Trigger>
            <p.Content class="po-content" @side="right" @align="start" @sideOffset={{6}}>
              Content
            </p.Content>
          </Popover>
        </div>
      </template>,
    )
    const popover = new PopoverWith()
    // to the right, 6px off
    await offBy(rect(popover.content!).left, rect(popover.trigger).right + 6).should.not.be.above(1)
    // top edges lined up
    await offBy(rect(popover.content!).top, rect(popover.trigger).top).should.not.be.above(1)
    await the(placementOf(popover.content!)).should.eql({ side: 'right', align: 'start' })
    await a11yAudit()
  })

  test('it flips to the other side when there is no room', async function () {
    await render(
      <template>
        <Styles />
        <div style="position: fixed; bottom: 4px; left: 600px">
          <Popover @defaultOpen={{true}} as |p|>
            <p.Trigger class="po-trigger">Low</p.Trigger>
            <p.Content class="po-content" @sideOffset={{4}}>Content</p.Content>
          </Popover>
        </div>
      </template>,
    )
    const popover = new PopoverWith()
    // no room below, so above
    await popover.read('side').should.equal('top')
    // above, 4px off
    await offBy(rect(popover.content!).bottom, rect(popover.trigger).top - 4).should.not.be.above(1)
    await a11yAudit()
  })

  test('start follows the text direction', async function () {
    await render(
      <template>
        <Styles />
        <div class="po-stage" dir="rtl">
          <Popover @defaultOpen={{true}} as |p|>
            <p.Trigger class="po-trigger">فتح</p.Trigger>
            <p.Content class="po-content" @align="start">المحتوى</p.Content>
          </Popover>
        </div>
      </template>,
    )
    const popover = new PopoverWith()
    // start is the right edge, right to left
    await offBy(rect(popover.content!).right, rect(popover.trigger).right).should.not.be.above(1)
    await a11yAudit()
  })

  test('an Anchor places the content instead of the trigger', async function () {
    await render(
      <template>
        <Styles />
        <div class="po-stage">
          <Popover @defaultOpen={{true}} as |p|>
            <p.Anchor id="anchor" style="width: 200px; height: 10px">
              <p.Trigger class="po-trigger">Open</p.Trigger>
            </p.Anchor>
            <p.Content class="po-content" @align="end">Content</p.Content>
          </Popover>
        </div>
      </template>,
    )
    const popover = new PopoverWith()
    const anchor = FixtureHarness.byId('anchor').element
    // below the anchor
    await offBy(rect(popover.content!).top, rect(anchor).bottom).should.not.be.above(1)
    // at its end
    await offBy(rect(popover.content!).right, rect(anchor).right).should.not.be.above(1)
    await a11yAudit()
  })

  test('an Arrow sits on the edge facing the trigger, and adds its height to the offset', async function () {
    await render(
      <template>
        <Styles />
        <div class="po-stage">
          <Popover @defaultOpen={{true}} as |p|>
            <p.Trigger class="po-trigger">Open</p.Trigger>
            <p.Content class="po-content" @sideOffset={{2}}>
              Content
              <p.Arrow />
            </p.Content>
          </Popover>
        </div>
      </template>,
    )
    const popover = new PopoverWith()
    const arrow = popover.arrow!
    await popover.attributeOf(popover.arrowSvg, 'aria-hidden').should.equal('true')
    // Radix’s triangle
    await popover.locate(popover.arrowTriangle).should.not.be.absent()
    // 2px + 5px
    await offBy(
      rect(popover.content!).top,
      rect(popover.trigger).bottom + 2 + 5,
    ).should.not.be.above(1)
    // pointing up at the trigger
    await the(arrow.style.transform).should.equal('rotate(180deg)')
    // centred on the trigger
    await offBy(
      rect(arrow).left + rect(arrow).width / 2,
      rect(popover.trigger).left + rect(popover.trigger).width / 2,
    ).should.not.be.above(1)
    await a11yAudit()
  })
}

module('Integration | primitives | popover', function (hooks) {
  setupRenderingTest(hooks)

  test('a click on the trigger opens it in the top layer, and focus moves in', async function () {
    await render(
      <template>
        <Popover as |p|>
          <p.Trigger>Open popover</p.Trigger>
          <p.Content>
            <a href="#help">Help</a>
            <input aria-label="Width" value="100%" />
          </p.Content>
        </Popover>
      </template>,
    )
    const popover = new PopoverWith()
    await popover.read('isOpen').should.be.false()
    await popover.tagNameOf('trigger').should.equal('button')
    await popover.attributeOf('trigger', 'type').should.equal('button')
    await popover.attributeOf('trigger', 'aria-haspopup').should.equal('dialog')
    await popover.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await popover.attributeOf('trigger', 'data-state').should.equal('closed')
    await popover.attributeOf('trigger', 'aria-controls').should.be.null()
    await popover.read('content').should.be.null()
    await a11yAudit()

    await popover.open()
    await popover.read('isOpen').should.be.true()
    // in the top layer
    await popover.read('isShown').should.be.true()
    const content = popover.content!
    await popover.attributeOf('content', 'role').should.equal('dialog')
    await popover.attributeOf('content', 'data-state').should.equal('open')
    await popover.attributeOf('content', 'tabindex').should.equal('-1')
    await popover.attributeOf('trigger', 'aria-controls').should.equal(content.id)
    // with no Title, its trigger names it
    await popover.read('label').should.equal('Open popover')
    // focus moves to its first focusable that isn’t a link
    await popover.isFocusedAt(popover.input).should.be.true()
    // Radix’s custom properties, for upstream’s classes
    await the(
      Boolean(content.style.getPropertyValue('--radix-popover-content-transform-origin')),
    ).should.be.true()
    await a11yAudit()

    await popover.close()
    await popover.read('isOpen').should.be.false()
    await popover.read('content').should.be.null()
    // focus goes back to the trigger
    await popover.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('Escape closes it and focus returns; a press outside closes it and leaves focus be', async function () {
    await render(
      <template>
        <button id="elsewhere" type="button">Elsewhere</button>
        <Popover as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content><button type="button">Inside</button></p.Content>
        </Popover>
      </template>,
    )
    const popover = new PopoverWith()
    await popover.open()
    await popover.pressEscape()
    // Escape closes it
    await popover.read('isOpen').should.be.false()
    // and focus returns to the trigger
    await popover.isFocusedAt('trigger').should.be.true()

    await popover.open()
    await pressOutside(FixtureHarness.byId('elsewhere').element)
    // a press outside closes it
    await popover.read('isOpen').should.be.false()
    // focus stays where the user pressed
    await popover.isFocusedAt('trigger').should.be.false()
    await a11yAudit()
  })

  test('a press on the trigger toggles it, without dismissing it first', async function () {
    await render(
      <template>
        <Popover as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content>Content</p.Content>
        </Popover>
      </template>,
    )
    const popover = new PopoverWith()
    await popover.open()
    // pointerdown on the trigger is inside the layer, then its click closes it once.
    await pressOutside(popover.trigger)
    await popover.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('it can start open', async function () {
    await render(
      <template>
        <Popover @defaultOpen={{true}} as |p|>
          <p.Trigger>Uncontrolled</p.Trigger>
          <p.Content>Content</p.Content>
        </Popover>
      </template>,
    )
    const popover = new PopoverWith()
    // @defaultOpen starts it open
    await popover.read('isOpen').should.be.true()
    await popover.read('isShown').should.be.true()
    await popover.close()
    await popover.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('its state can be controlled', async function () {
    const state = new State()
    await render(
      <template>
        <Popover @name="controlled" @open={{state.open}} @onOpenChange={{state.setOpen}} as |p|>
          <p.Trigger>Controlled</p.Trigger>
          <p.Content>Content</p.Content>
        </Popover>
      </template>,
    )
    const controlled = new PopoverWith('controlled')

    await controlled.toggle()
    // @onOpenChange hears the request
    await the(state.changes).should.eql([true])
    await controlled.read('isOpen').should.be.true()

    state.open = false
    await settled()
    // the caller closes it
    await controlled.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a Title names it and a Description describes it; an aria-label of your own wins', async function () {
    await render(
      <template>
        <Popover @name="titled" @defaultOpen={{true}} as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content>
            <p.Title>Dimensions</p.Title>
            <p.Description>Set the dimensions for the layer.</p.Description>
            <p.Close>Done</p.Close>
          </p.Content>
        </Popover>
      </template>,
    )
    const titled = new PopoverWith('titled')
    await titled.read('label').should.equal('Dimensions')
    await titled.read('title').should.equal('Dimensions')
    await titled.read('description').should.equal('Set the dimensions for the layer.')
    await titled.tagNameOf(titled.queryPart('title')).should.equal('h2')
    await a11yAudit()

    await titled.clickClose()
    // Close closes it
    await titled.read('isOpen').should.be.false()
    await titled.isFocusedAt('trigger').should.be.true()

    await render(
      <template>
        <Popover @name="labelled" @defaultOpen={{true}} as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content aria-label="Settings">Content</p.Content>
        </Popover>
      </template>,
    )
    const labelled = new PopoverWith('labelled')
    await labelled.read('label').should.equal('Settings')
    await labelled.attributeOf('content', 'aria-labelledby').should.be.null()
    await a11yAudit()
  })

  test('Tab goes round inside it, as in Radix’s popover', async function () {
    await render(
      <template>
        <Popover as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content>
            <button id="first" type="button">First</button>
            <button id="last" type="button">Last</button>
          </p.Content>
        </Popover>
        <button type="button">After</button>
      </template>,
    )
    const popover = new PopoverWith()
    await popover.open()
    await FixtureHarness.byId('first').isFocusedAt().should.be.true()
    await tab()
    await FixtureHarness.byId('last').isFocusedAt().should.be.true()
    await tab()
    // from the last, back to the first
    await FixtureHarness.byId('first').isFocusedAt().should.be.true()
    await tab({ shift: true })
    // and back the other way
    await FixtureHarness.byId('last').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('a modal one keeps focus in and the pointer off the page, until it closes', async function () {
    await render(
      <template>
        <button id="outside" type="button">Outside</button>
        <Popover @modal={{true}} as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content><button id="inside" type="button">Inside</button></p.Content>
        </Popover>
      </template>,
    )
    const popover = new PopoverWith()
    await popover.open()
    await FixtureHarness.byId('inside').isFocusedAt().should.be.true()
    // the page ignores the pointer
    await the(document.body.style.pointerEvents).should.equal('none')
    // but the content takes it
    await the(popover.content!.style.pointerEvents).should.equal('auto')
    // the page is hidden, as Radix’s
    await FixtureHarness.byId('outside').attributeOf('element', 'aria-hidden').should.equal('true')
    // the trigger too
    await popover.attributeOf('trigger', 'aria-hidden').should.equal('true')
    // but not the content
    await popover.attributeOf('content', 'aria-hidden').should.be.null()
    // and the page doesn’t scroll
    await the(isScrollLocked()).should.be.true()

    await FixtureHarness.byId('outside').locate().focus()
    // focus that leaves is brought back
    await FixtureHarness.byId('inside').isFocusedAt().should.be.true()
    // and doesn’t close it
    await popover.read('isOpen').should.be.true()

    await popover.pressEscape()
    await popover.read('isOpen').should.be.false()
    // the pointer is back
    await the(document.body.style.pointerEvents).should.equal('')
    // the page is heard again
    await FixtureHarness.byId('outside').attributeOf('element', 'aria-hidden').should.be.null()
    // and scrolls again
    await the(isScrollLocked()).should.be.false()
    await popover.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('focus moving outside closes a non-modal one', async function () {
    await render(
      <template>
        <button id="outside" type="button">Outside</button>
        <Popover as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content><button type="button">Inside</button></p.Content>
        </Popover>
      </template>,
    )
    const popover = new PopoverWith()
    await popover.open()
    // the page is still heard
    await FixtureHarness.byId('outside').attributeOf('element', 'aria-hidden').should.be.null()
    // and still scrolls
    await the(isScrollLocked()).should.be.false()
    await FixtureHarness.byId('outside').locate().focus()
    await popover.read('isOpen').should.be.false()
    // focus stays where it went
    await FixtureHarness.byId('outside').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('a popover inside another is nested in it: pressing it leaves the outer open', async function () {
    await render(
      <template>
        <Popover @name="outer" as |outer|>
          <outer.Trigger>Outer</outer.Trigger>
          <outer.Content>
            <Popover @name="inner" as |inner|>
              <inner.Trigger>Inner</inner.Trigger>
              <inner.Content><button type="button">Deep</button></inner.Content>
            </Popover>
          </outer.Content>
        </Popover>
      </template>,
    )
    const outer = new PopoverWith('outer')
    const inner = new PopoverWith('inner')
    await outer.open()
    await inner.open()
    await inner.read('isShown').should.be.true()
    await inner.locate(inner.button).click()
    // a press in the inner one is inside the outer one
    await outer.read('isOpen').should.be.true()

    await inner.pressEscape()
    // Escape closes the top one
    await inner.read('isOpen').should.be.false()
    // and only it
    await outer.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('the trigger can be your own element, and the parts take @as', async function () {
    const state = new State()
    await render(
      <template>
        <Popover @open={{state.open}} @onOpenChange={{state.setOpen}} as |p|>
          <span role="button" tabindex="0" id="own" {{p.trigger}}>Own trigger</span>
          <p.Content @as="section" aria-label="Details">
            <p.Close @as="span" role="button" tabindex="0">Close</p.Close>
          </p.Content>
          <button type="button" {{on "click" (fn p.setOpen true)}}>Open from outside</button>
        </Popover>
      </template>,
    )
    const popover = new PopoverWith()
    // its own id stays
    await popover.attributeOf('trigger', 'id').should.equal('own')
    await popover.open()
    await popover.tagNameOf('content').should.equal('section')
    await popover.tagNameOf(popover.queryPart('close')).should.equal('span')
    await a11yAudit()
  })

  test('@forceMount keeps the content rendered while closed', async function () {
    await render(
      <template>
        <Popover as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content @forceMount={{true}} aria-label="Always">Content</p.Content>
        </Popover>
      </template>,
    )
    const popover = new PopoverWith()
    await popover.attributeOf('content', 'data-state').should.equal('closed')
    // and it doesn’t take focus while closed
    await popover.isFocusedAt('trigger').should.be.false()
    await popover.open()
    await popover.attributeOf('content', 'data-state').should.equal('open')
    await a11yAudit()
  })

  test('ember-primitives’ arguments and yields: placement, offset, reference and data', async function () {
    await render(
      <template>
        <Styles />
        <div class="po-stage">
          <Popover @defaultOpen={{true}} @placement="top-start" @offsetOptions={{8}} as |p|>
            <button id="reference" type="button" class="po-trigger" {{p.reference}}>Ref</button>
            <p.Content
              class="po-content"
              aria-label="Floating"
              data-test-placement={{p.data.placement}}
            >
              Content
              <div id="own-arrow" style="width: 8px; height: 6px" {{p.arrow}}></div>
            </p.Content>
          </Popover>
        </div>
      </template>,
    )
    const popover = new PopoverWith()
    const reference = FixtureHarness.byId('reference').element
    // above, 8px off, and the arrow’s height
    await offBy(rect(popover.content!).bottom, rect(reference).top - 8 - 6).should.not.be.above(1)
    // at the start
    await offBy(rect(popover.content!).left, rect(reference).left).should.not.be.above(1)
    // data is yielded
    await popover.attributeOf('content', 'data-test-placement').should.equal('top-start')
    // your own element can be the arrow
    await the(FixtureHarness.byId('own-arrow').element.style.position).should.equal('absolute')
    await a11yAudit()
  })

  test('flipOptions’ elementContext "both" flips when a scroll container clips the trigger', async function () {
    await render(
      <template>
        <Styles />
        <div class="po-stage" style="height: 60px; overflow: auto">
          <div style="height: 200px; padding-top: 50px">
            <Popover @defaultOpen={{true}} @flipOptions={{hash elementContext="both"}} as |p|>
              <p.Trigger class="po-trigger">Open</p.Trigger>
              <p.Content class="po-content" aria-label="Flips">Content</p.Content>
            </Popover>
          </div>
        </div>
      </template>,
    )
    const popover = new PopoverWith()
    // only Floating UI can tell
    await the(
      anchorMode(popover.trigger, { flipOptions: { elementContext: 'both' } }),
    ).should.equal('floating-ui')
    // the trigger is clipped below, so it goes above
    await popover.read('side').should.equal('top')
    await a11yAudit()
  })
})

module('Integration | primitives | popover | placement, CSS anchor positioning', function (hooks) {
  setupRenderingTest(hooks)

  test('it uses CSS anchor positioning where the browser has it', async function () {
    await render(
      <template>
        <Popover @defaultOpen={{true}} as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Content aria-label="Content">Content</p.Content>
        </Popover>
      </template>,
    )
    const popover = new PopoverWith()
    const expected =
      isAnchorFallbackForced() || !supportsAnchorPositioning() ? 'floating-ui' : 'css'
    await the(anchorMode(popover.trigger)).should.equal(expected)
    if (expected === 'css') {
      // position-anchor
      await the(
        Boolean(popover.content!.style.getPropertyValue('position-anchor')),
      ).should.be.true()
    }
    await a11yAudit()
  })

  placementTests(hooks)
})

module('Integration | primitives | popover | placement, Floating UI', function (hooks) {
  setupRenderingTest(hooks)
  setupAnchorFallback(hooks)
  placementTests(hooks)
})

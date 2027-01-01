import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { array } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
// Renamed: a template's own `(modifier …)` keyword would otherwise mean this function.
import { modifier as functionModifier } from 'ember-modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ANCHOR_PROPERTIES,
  FloatingUI,
  anchorMode,
  anchorTo,
  isAnchorFallbackForced,
  supportsAnchorPositioning,
  type Align,
  type AnchorData,
  type AnchorMode,
  type Middleware,
  type Side,
  type VirtualElement,
} from '@ember-joinery/primitives/anchor'
import { topLayer } from '@ember-joinery/primitives/layer'
import { placementOf, setupAnchorFallback, the, type TestHooks } from '@ember-joinery/test-support'
import {
  FxLayeredPopover,
  FxLayeredPopoverHarness,
} from 'test-app/tests/fixtures/primitives/layered-popover'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** Fixed sizes, and none of the browser's popover border or padding, so edges line up. */
const Styles = <template>
  <style>
    .anchor-stage {
      position: fixed;
      top: 200px;
      left: 300px;
    }
    .anchor-trigger {
      width: 60px;
      height: 20px;
      padding: 0;
      border: 0;
    }
    .anchor-content {
      width: 100px;
      height: 40px;
      padding: 0;
      border: 0;
      overflow: visible;
    }
    .anchor-wide {
      width: 300px;
    }
    .anchor-arrow {
      display: block;
      width: 10px;
      height: 5px;
    }
    /* As upstream's dropdown menu: w-(--radix-dropdown-menu-trigger-width). */
    .anchor-follows {
      width: var(--jn-anchor-width);
    }
    /* As upstream's duration-100, which leaves transition-property at its initial all. */
    .anchor-slow {
      transition-duration: 10s;
    }
  </style>
</template>

class Placement {
  @tracked side: Side = 'bottom'
  @tracked align: Align = 'center'
}

class ArrowState {
  @tracked arrow: HTMLElement | null = null
  @tracked shown = true
}

/** Hands the element to the state once the render is over, as a component's part would. */
const capture = functionModifier((element: HTMLElement, [state]: [ArrowState]) => {
  queueMicrotask(() => (state.arrow = element))
})

const rect = (element: Element) => element.getBoundingClientRect()

/** Checks `actual` is within 1px of `expected`; a failure names the check and both values. */
async function near(actual: number, expected: number, message: string) {
  const off = Math.abs(actual - expected) > 1
  await the(off ? `${message} (${actual} ≈ ${expected})` : message).should.equal(message)
}

/** What anchoring should use in this run: CI's fallback run forces Floating UI everywhere. */
function expectedMode(): AnchorMode {
  return isAnchorFallbackForced() || !supportsAnchorPositioning() ? 'floating-ui' : 'css'
}

/** Checks the content sits on the side and at the alignment asked for, `offset` away. */
async function assertPlaced(
  trigger: Element,
  content: Element,
  side: Side,
  align: Align,
  offset: number,
) {
  const t = rect(trigger)
  const c = rect(content)
  const what = `${side} ${align}`
  if (side === 'bottom') await near(c.top, t.bottom + offset, `${what}: below`)
  if (side === 'top') await near(c.bottom, t.top - offset, `${what}: above`)
  if (side === 'right') await near(c.left, t.right + offset, `${what}: to the right`)
  if (side === 'left') await near(c.right, t.left - offset, `${what}: to the left`)
  const vertical = side === 'top' || side === 'bottom'
  if (align === 'center' && vertical) {
    await near(c.left + c.width / 2, t.left + t.width / 2, `${what}: centred`)
  } else if (align === 'center') {
    await near(c.top + c.height / 2, t.top + t.height / 2, `${what}: centred`)
  } else if (vertical) {
    if (align === 'start') await near(c.left, t.left, `${what}: left edges`)
    else await near(c.right, t.right, `${what}: right edges`)
  } else if (align === 'start') {
    await near(c.top, t.top, `${what}: top edges`)
  } else {
    await near(c.bottom, t.bottom, `${what}: bottom edges`)
  }
  // data-side and data-align
  await the(placementOf(content)).should.eql({ side, align })
}

/** The behaviour both modes share: each module runs these. */
function anchoringTests(hooks: TestHooks) {
  void hooks

  test('it places the content below its trigger, centred, and says where', async function () {
    await render(
      <template>
        <Styles />
        <div class="anchor-stage">
          <FxLayeredPopover @sideOffset={{4}} as |p|>
            <p.Trigger class="anchor-trigger">Open</p.Trigger>
            <p.Content class="anchor-content">Content</p.Content>
          </FxLayeredPopover>
        </div>
      </template>,
    )
    const popover = new FxLayeredPopoverHarness()
    await popover.open()
    await popover.read('isInTopLayer').should.be.true()
    await assertPlaced(popover.trigger, popover.content!, 'bottom', 'center', 4)
    await a11yAudit()
  })

  test('it places the content on each side, at each alignment', async function () {
    const placement = new Placement()
    await render(
      <template>
        <Styles />
        <div class="anchor-stage">
          <FxLayeredPopover
            @defaultOpen={{true}}
            @side={{placement.side}}
            @align={{placement.align}}
            @sideOffset={{6}}
            as |p|
          >
            <p.Trigger class="anchor-trigger">Open</p.Trigger>
            <p.Content class="anchor-content">Content</p.Content>
          </FxLayeredPopover>
        </div>
      </template>,
    )
    const popover = new FxLayeredPopoverHarness()
    for (const side of ['top', 'right', 'bottom', 'left'] as const) {
      for (const align of ['start', 'center', 'end'] as const) {
        placement.side = side
        placement.align = align
        await settled()
        await assertPlaced(popover.trigger, popover.content!, side, align, 6)
      }
    }
    await a11yAudit()
  })

  test('it flips to the other side when there is no room', async function () {
    await render(
      <template>
        <Styles />
        <div style="position: fixed; bottom: 4px; left: 300px">
          <FxLayeredPopover @defaultOpen={{true}} @sideOffset={{4}} as |p|>
            <p.Trigger class="anchor-trigger">Open</p.Trigger>
            <p.Content class="anchor-content">Content</p.Content>
          </FxLayeredPopover>
        </div>
      </template>,
    )
    const popover = new FxLayeredPopoverHarness()
    await assertPlaced(popover.trigger, popover.content!, 'top', 'center', 4)
    await a11yAudit()
  })

  test('it shifts along the side to stay in view', async function () {
    await render(
      <template>
        <Styles />
        <div style="position: fixed; top: 200px; left: 0">
          <FxLayeredPopover @defaultOpen={{true}} as |p|>
            <p.Trigger class="anchor-trigger">Open</p.Trigger>
            <p.Content class="anchor-content anchor-wide">Content</p.Content>
          </FxLayeredPopover>
        </div>
      </template>,
    )
    const popover = new FxLayeredPopoverHarness()
    const c = rect(popover.content!)
    // centred on a trigger at the edge, it stays on screen
    await the(c.left).should.not.be.below(-0.5)
    await near(c.top, rect(popover.trigger).bottom, 'still below its trigger')
    await the(placementOf(popover.content!)).should.eql({ side: 'bottom', align: 'center' })
    await a11yAudit()
  })

  test('start and end follow the text direction', async function () {
    await render(
      <template>
        <Styles />
        <div class="anchor-stage" dir="rtl">
          <FxLayeredPopover @defaultOpen={{true}} @align="start" as |p|>
            <p.Trigger class="anchor-trigger">فتح</p.Trigger>
            <p.Content class="anchor-content">المحتوى</p.Content>
          </FxLayeredPopover>
        </div>
      </template>,
    )
    const popover = new FxLayeredPopoverHarness()
    const t = rect(popover.trigger)
    const c = rect(popover.content!)
    await near(c.right, t.right, 'start is the right edge, right to left')
    await the(placementOf(popover.content!)).should.eql({ side: 'bottom', align: 'start' })
    await a11yAudit()
  })

  test('it sets the anchor’s size and the arrow’s place, as Radix’s Popper does', async function () {
    const state = new ArrowState()
    await render(
      <template>
        <Styles />
        <div class="anchor-stage">
          <button id="trigger" type="button" class="anchor-trigger">Trigger</button>
        </div>
        <div
          id="content"
          class="anchor-content"
          {{topLayer}}
          {{anchorTo "#trigger" side="bottom" sideOffset=2 arrow=state.arrow}}
        >
          Content
          <span id="arrow" class="anchor-arrow" {{capture state}}></span>
        </div>
      </template>,
    )
    const trigger = FixtureHarness.byId('trigger').element
    const content = FixtureHarness.byId('content').element
    const arrow = FixtureHarness.byId('arrow').element

    // The arrow's height adds to the offset, so its tip touches the trigger.
    await assertPlaced(trigger, content, 'bottom', 'center', 2 + 5)
    const style = content.style
    await the(style.getPropertyValue(ANCHOR_PROPERTIES.width)).should.equal(
      `${rect(trigger).width}px`,
    )
    await the(style.getPropertyValue(ANCHOR_PROPERTIES.height)).should.equal(
      `${rect(trigger).height}px`,
    )
    await the(style.getPropertyValue(ANCHOR_PROPERTIES.availableHeight)).should.match(/px$/)
    // it grows from the arrow’s tip
    await the(style.getPropertyValue(ANCHOR_PROPERTIES.transformOrigin)).should.equal(
      `${45 + 5}px -5px`,
    )

    await the(arrow.style.position).should.equal('absolute')
    // on the edge facing the trigger
    await the(arrow.style.top).should.equal('0px')
    // pointing at it
    await the(arrow.style.transform).should.equal('rotate(180deg)')
    await near(
      rect(arrow).left + rect(arrow).width / 2,
      rect(trigger).left + rect(trigger).width / 2,
      'centred on the trigger',
    )
    await a11yAudit()
  })

  test('content as wide as its anchor is measured at that width, so its first place is its last', async function () {
    const measured: Array<[floating: number, reference: number]> = []
    const record = (data: AnchorData) => {
      if (data.rects.floating.width > 0) {
        measured.push([data.rects.floating.width, data.rects.reference.width])
      }
    }
    await render(
      <template>
        <Styles />
        <div class="anchor-stage">
          <button id="trigger" type="button" class="anchor-trigger anchor-wide">Trigger</button>
        </div>
        <div
          id="content"
          class="anchor-content anchor-follows"
          {{topLayer}}
          {{anchorTo "#trigger" align="end" setData=record}}
        >Content</div>
      </template>,
    )
    const trigger = FixtureHarness.byId('trigger').element
    const content = FixtureHarness.byId('content').element
    // it said where it went
    await the(measured.length).should.be.above(0)
    // every placement measured the content at the anchor’s width: no placement is off
    await the(
      measured.filter(([floating, reference]) => Math.abs(floating - reference) > 0.5),
    ).should.eql([])
    await near(rect(content).width, rect(trigger).width, 'as wide as its anchor')
    await assertPlaced(trigger, content, 'bottom', 'end', 0)
    await a11yAudit()
  })

  test('a transition of the content’s own doesn’t slide it into place', async function () {
    await render(
      <template>
        <Styles />
        <div class="anchor-stage">
          <button id="trigger" type="button" class="anchor-trigger">Trigger</button>
        </div>
        <div
          id="content"
          class="anchor-content anchor-slow"
          {{topLayer}}
          {{anchorTo "#trigger" side="right" align="start" sideOffset=4}}
        >Content</div>
      </template>,
    )
    const trigger = FixtureHarness.byId('trigger').element
    const content = FixtureHarness.byId('content').element
    const placing = content
      .getAnimations()
      .filter(
        animation =>
          animation instanceof CSSTransition &&
          /^(left|top|right|bottom|margin)/.test(animation.transitionProperty),
      )
      .map(animation => (animation as CSSTransition).transitionProperty)
    // no transition moves it
    await the(placing).should.eql([])
    await assertPlaced(trigger, content, 'right', 'start', 4)
    await a11yAudit()
  })

  test('it ignores the browser’s resize loop message, which a content sized by its anchor can cause', async function () {
    const seen: unknown[] = []
    const original = window.onerror
    window.onerror = (message: unknown) => {
      seen.push(message)
      return true
    }
    try {
      await render(
        <template>
          <Styles />
          <div class="anchor-stage">
            <button id="trigger" type="button" class="anchor-trigger">Trigger</button>
          </div>
          <div id="content" class="anchor-content" {{topLayer}} {{anchorTo "#trigger"}}>
            Content
          </div>
        </template>,
      )
      const handler = window.onerror as NonNullable<typeof window.onerror>
      // the loop message is handled
      await the(
        handler('ResizeObserver loop completed with undelivered notifications.'),
      ).should.be.true()
      handler('A real error')
      // other errors still reach the handler
      await the(seen).should.eql(['A real error'])
    } finally {
      window.onerror = original
    }
    await a11yAudit()
  })

  test('it puts back everything it set when it stops', async function () {
    const state = new ArrowState()
    await render(
      <template>
        <Styles />
        <div class="anchor-stage">
          <button id="trigger" type="button" class="anchor-trigger">Trigger</button>
        </div>
        <div
          id="content"
          class="anchor-content"
          {{! eslint-disable-next-line ember/template-simple-modifiers -- The test is about a modifier made from a modifier. }}
          {{(if state.shown (modifier (modifier anchorTo "#trigger") side="right"))}}
        >Content</div>
      </template>,
    )
    const trigger = FixtureHarness.byId('trigger').element
    const content = FixtureHarness.byId('content')
    await content.attributeOf('element', 'data-side').should.equal('right')

    state.shown = false
    await settled()
    await content.attributeOf('element', 'data-side').should.be.null()
    await content.attributeOf('element', 'data-align').should.be.null()
    // no inline styles left
    await content.attributeOf('element', 'style').should.be.null()
    // nor an anchor name
    await the(trigger.style.getPropertyValue('anchor-name')).should.equal('')
    await a11yAudit()
  })

  test('FloatingUI yields the modifiers and the data, as ember-primitives’ does', async function () {
    await render(
      <template>
        <Styles />
        <div class="anchor-stage">
          <FloatingUI @placement="top-start" @offsetOptions={{8}} as |reference floating util|>
            <button id="trigger" type="button" class="anchor-trigger" {{reference}}>Trigger</button>
            {{#if floating}}
              <div
                id="content"
                class="anchor-content"
                data-test-placement={{util.data.placement}}
                data-test-mode={{util.data.mode}}
                {{topLayer}}
                {{floating}}
              >Content</div>
            {{/if}}
          </FloatingUI>
        </div>
      </template>,
    )
    const trigger = FixtureHarness.byId('trigger').element
    const content = FixtureHarness.byId('content').element
    await assertPlaced(trigger, content, 'top', 'start', 8)
    await FixtureHarness.byId('content')
      .attributeOf('element', 'data-test-placement')
      .should.equal('top-start')
    await FixtureHarness.byId('content')
      .attributeOf('element', 'data-test-mode')
      .should.equal(expectedMode())
    await a11yAudit()
  })

  test('custom middleware runs, through Floating UI', async function () {
    let ran = 0
    const spy: Middleware = {
      name: 'spy',
      fn: ({ x, y }) => {
        ran += 1
        return { x: x + 10, y }
      },
    }
    await render(
      <template>
        <Styles />
        <div class="anchor-stage">
          <FloatingUI @middleware={{array spy}} as |reference floating util|>
            <button id="trigger" type="button" class="anchor-trigger" {{reference}}>Trigger</button>
            {{#if floating}}
              <div
                id="content"
                class="anchor-content"
                data-test-mode={{util.data.mode}}
                {{topLayer}}
                {{floating}}
              >Content</div>
            {{/if}}
          </FloatingUI>
        </div>
      </template>,
    )
    const trigger = FixtureHarness.byId('trigger').element
    const content = FixtureHarness.byId('content').element
    // the middleware ran
    await the(ran).should.be.above(0)
    await FixtureHarness.byId('content')
      .attributeOf('element', 'data-test-mode')
      .should.equal('floating-ui')
    await near(
      rect(content).left + rect(content).width / 2,
      rect(trigger).left + rect(trigger).width / 2 + 10,
      'and moved the element',
    )
    await a11yAudit()
  })

  test('a virtual reference, such as a pointer position', async function () {
    const virtual: VirtualElement = {
      getBoundingClientRect: () => new DOMRect(150, 120, 0, 0),
    }
    await render(
      <template>
        <Styles />
        <div class="anchor-content" id="content" {{topLayer}} {{anchorTo virtual align="start"}}>
          Menu
        </div>
      </template>,
    )
    const content = FixtureHarness.byId('content').element
    await near(rect(content).top, 120, 'below the point')
    await near(rect(content).left, 150, 'starting at it')
    // which only Floating UI can follow
    await the(anchorMode(virtual)).should.equal('floating-ui')
    await a11yAudit()
  })
}

module('Integration | primitives | anchor', function (hooks) {
  setupRenderingTest(hooks)

  anchoringTests(hooks)

  test('it uses CSS anchor positioning where the browser has it', async function () {
    await render(
      <template>
        <Styles />
        <div class="anchor-stage">
          <button id="trigger" type="button" class="anchor-trigger">Trigger</button>
        </div>
        <div id="content" class="anchor-content" {{topLayer}} {{anchorTo "#trigger"}}>Content</div>
      </template>,
    )
    const trigger = FixtureHarness.byId('trigger').element
    const content = FixtureHarness.byId('content').element
    await the(anchorMode(trigger)).should.equal(expectedMode())
    if (expectedMode() === 'css') {
      const name = content.style.getPropertyValue('position-anchor')
      // the content names its anchor
      await the(name).should.match(/^--jn-anchor-/)
      await the(trigger.style.getPropertyValue('anchor-name')).should.equal(name)
      await the(content.style.getPropertyValue('position-area')).should.equal('bottom')
      await the(content.style.getPropertyValue('position-try-fallbacks')).should.equal('flip-block')
    } else {
      // this run forces the Floating UI fallback, or the browser has no anchors
      await the(expectedMode()).should.equal('floating-ui')
    }
    await a11yAudit()
  })
})

module('Integration | primitives | anchor (Floating UI fallback)', function (hooks) {
  setupRenderingTest(hooks)
  setupAnchorFallback(hooks)

  anchoringTests(hooks)

  test('the forced fallback positions with Floating UI', async function () {
    await render(
      <template>
        <Styles />
        <div class="anchor-stage">
          <button id="trigger" type="button" class="anchor-trigger">Trigger</button>
        </div>
        <div id="content" class="anchor-content" {{topLayer}} {{anchorTo "#trigger"}}>Content</div>
      </template>,
    )
    const trigger = FixtureHarness.byId('trigger').element
    const content = FixtureHarness.byId('content').element
    await the(isAnchorFallbackForced()).should.be.true()
    await the(anchorMode(trigger)).should.equal('floating-ui')
    // no CSS anchor
    await the(content.style.getPropertyValue('position-anchor')).should.equal('')
    await the(trigger.style.getPropertyValue('anchor-name')).should.equal('')
    // placed by coordinates
    await the(content.style.left).should.match(/px$/)
    await the(content.style.top).should.match(/px$/)
    await a11yAudit()
  })
})

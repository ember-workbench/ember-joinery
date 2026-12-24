import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled, waitUntil } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Tooltip, TooltipProvider } from '@ember-joinery/primitives/tooltip'
import {
  TooltipHarness,
  hover,
  placementOf,
  press,
  pressOutside,
  setupAnchorFallback,
  the,
  unhover,
  type TestHooks,
} from '@ember-joinery/test-support'
import { ProviderPageHarness } from 'test-app/tests/helpers/harnesses/primitives/tooltip'

/** Fixed sizes, and none of the browser's popover border or padding, so edges line up. */
const Styles = <template>
  <style>
    .tt-stage {
      position: fixed;
      top: 200px;
      left: 300px;
      display: flex;
      gap: 40px;
    }
    .tt-trigger {
      width: 60px;
      height: 20px;
      padding: 0;
      border: 0;
    }
    .tt-content {
      width: 100px;
      height: 30px;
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

/** Checks that two lengths are the same to within a pixel. */
async function near(actual: number, expected: number) {
  await the(Math.abs(actual - expected) <= 1).should.be.true()
}

const sleep = (ms: number) => new Promise(resolve => setTimeout(resolve, ms))

function placementTests(hooks: TestHooks) {
  void hooks

  test('it goes above its trigger by default, and flips when there is no room', async function () {
    await render(
      <template>
        <Styles />
        <div class="tt-stage">
          <Tooltip @name="top" @defaultOpen={{true}} as |t|>
            <t.Trigger class="tt-trigger">Top</t.Trigger>
            <t.Content class="tt-content">Above</t.Content>
          </Tooltip>
        </div>
      </template>,
    )
    const top = new TooltipHarness('top')
    // above, touching it
    await near(rect(top.content!).bottom, rect(top.trigger).top)
    await the(placementOf(top.content!)).should.eql({ side: 'top', align: 'center' })

    await render(
      <template>
        <Styles />
        <div style="position: fixed; bottom: 4px; left: 300px">
          <Tooltip @defaultOpen={{true}} as |t|>
            <t.Trigger class="tt-trigger">Low</t.Trigger>
            <t.Content class="tt-content" @side="bottom" @sideOffset={{4}}>Above</t.Content>
          </Tooltip>
        </div>
      </template>,
    )
    const flipped = new TooltipHarness()
    // no room below, so above
    await flipped.read('side').should.equal('top')
    // above, 4px off
    await near(rect(flipped.content!).bottom, rect(flipped.trigger).top - 4)
    await a11yAudit()
  })

  test('each side, and an arrow that points at the trigger', async function () {
    await render(
      <template>
        <Styles />
        <div class="tt-stage">
          <Tooltip @defaultOpen={{true}} as |t|>
            <t.Trigger class="tt-trigger">Left</t.Trigger>
            <t.Content class="tt-content" @side="left">
              Left
              <t.Arrow />
            </t.Content>
          </Tooltip>
        </div>
      </template>,
    )
    const tooltip = new TooltipHarness()
    await tooltip.read('side').should.equal('left')
    // to the left, the arrow’s height off
    await near(rect(tooltip.content!).right, rect(tooltip.trigger).left - 5)
    await the(tooltip.arrow!.style.transform).should.equal(
      'translateY(50%) rotate(-90deg) translateX(50%)',
    )
    await a11yAudit()
  })
}

module('Integration | primitives | tooltip', function (hooks) {
  setupRenderingTest(hooks)

  test('resting the pointer on the trigger opens it after its delay; moving away closes it', async function () {
    await render(
      <template>
        <Tooltip @delayDuration={{50}} as |t|>
          <t.Trigger>Hover</t.Trigger>
          <t.Content>Add to library</t.Content>
        </Tooltip>
      </template>,
    )
    const tooltip = new TooltipHarness()
    await tooltip.tagNameOf('trigger').should.equal('button')
    await tooltip.attributeOf('trigger', 'type').should.equal('button')
    await tooltip.read('state').should.equal('closed')
    await tooltip.read('description').should.equal('')

    const started = performance.now()
    await tooltip.hover()
    // it waited for the delay
    await the(performance.now() - started >= 45).should.be.true()
    await tooltip.read('isOpen').should.be.true()
    await tooltip.read('state').should.equal('delayed-open')
    // in the top layer
    await tooltip.read('isShown').should.be.true()
    await tooltip.attributeOf('content', 'role').should.equal('tooltip')
    await tooltip.attributeOf('content', 'data-state').should.equal('delayed-open')
    // the trigger is described by it
    await tooltip.read('description').should.equal('Add to library')
    // Radix’s custom properties, for upstream’s classes
    await the(
      Boolean(tooltip.content!.style.getPropertyValue('--radix-tooltip-content-transform-origin')),
    ).should.be.true()
    await a11yAudit()

    await tooltip.unhover()
    await tooltip.read('isOpen').should.be.false()
    await tooltip.read('content').should.be.null()
    await tooltip.attributeOf('trigger', 'aria-describedby').should.be.null()
    await a11yAudit()
  })

  test('focus opens it at once and blur closes it; a press on the trigger closes it', async function () {
    await render(
      <template>
        <Tooltip as |t|>
          <t.Trigger>Focus me</t.Trigger>
          <t.Content>Described</t.Content>
        </Tooltip>
      </template>,
    )
    const tooltip = new TooltipHarness()
    await tooltip.focus()
    // no delay for the keyboard
    await tooltip.read('state').should.equal('instant-open')
    await tooltip.blur()
    await tooltip.read('isOpen').should.be.false()

    await tooltip.focus()
    await press(tooltip.trigger)
    // a press closes it, and the focus it brings doesn’t reopen it
    await tooltip.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('Escape and a press outside close it', async function () {
    await render(
      <template>
        <Tooltip as |t|>
          <t.Trigger>Trigger</t.Trigger>
          <t.Content>Tip</t.Content>
        </Tooltip>
      </template>,
    )
    const tooltip = new TooltipHarness()
    await tooltip.focus()
    await tooltip.pressEscape()
    // Escape
    await tooltip.read('isOpen').should.be.false()

    await tooltip.hover()
    await tooltip.read('isOpen').should.be.true()
    await pressOutside()
    // a press outside
    await tooltip.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the pointer can move from the trigger onto it, and leaving it closes it', async function () {
    await render(
      <template>
        <Styles />
        <div class="tt-stage">
          <Tooltip @delayDuration={{0}} as |t|>
            <t.Trigger class="tt-trigger">Trigger</t.Trigger>
            <t.Content class="tt-content" @sideOffset={{4}}>Hover me too</t.Content>
          </Tooltip>
        </div>
      </template>,
    )
    const tooltip = new TooltipHarness()
    await tooltip.hover()
    await tooltip.hoverContent()
    // crossing the gap keeps it open
    await tooltip.read('isOpen').should.be.true()

    await unhover(tooltip.content!, { away: tooltip.trigger })
    // leaving it for elsewhere closes it
    await tooltip.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('with @disableHoverableContent, leaving the trigger closes it at once', async function () {
    await render(
      <template>
        <Styles />
        <div class="tt-stage">
          <Tooltip @delayDuration={{0}} @disableHoverableContent={{true}} as |t|>
            <t.Trigger class="tt-trigger">Trigger</t.Trigger>
            <t.Content class="tt-content">Tip</t.Content>
          </Tooltip>
        </div>
      </template>,
    )
    const tooltip = new TooltipHarness()
    await tooltip.hover()
    await tooltip.read('isOpen').should.be.true()
    await unhover(tooltip.trigger, { side: 'top', distance: 1 })
    // even towards the tooltip
    await tooltip.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a touch doesn’t open it', async function () {
    await render(
      <template>
        <Tooltip @delayDuration={{0}} as |t|>
          <t.Trigger>Trigger</t.Trigger>
          <t.Content>Tip</t.Content>
        </Tooltip>
      </template>,
    )
    const tooltip = new TooltipHarness()
    await tooltip.hover({ pointerType: 'touch' })
    await tooltip.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('only one is open at a time', async function () {
    await render(
      <template>
        <Tooltip @name="one" as |t|>
          <t.Trigger>One</t.Trigger>
          <t.Content>First</t.Content>
        </Tooltip>
        <Tooltip @name="two" as |t|>
          <t.Trigger>Two</t.Trigger>
          <t.Content>Second</t.Content>
        </Tooltip>
      </template>,
    )
    const one = new TooltipHarness('one')
    const two = new TooltipHarness('two')
    await one.focus()
    await one.read('isOpen').should.be.true()
    // Just after the first opened, the second opens at once, and the first closes.
    await hover(two.trigger)
    await waitUntil(() => two.isOpen)
    // opening one closes the other
    await one.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a provider’s tooltips share their delays: just after one closes, the next opens at once', async function () {
    await render(
      <template>
        <TooltipProvider @delayDuration={{60}} @skipDelayDuration={{200}}>
          <Tooltip @name="bold" as |t|>
            <t.Trigger>Bold</t.Trigger>
            <t.Content>Bold</t.Content>
          </Tooltip>
          <Tooltip @name="italic" as |t|>
            <t.Trigger>Italic</t.Trigger>
            <t.Content>Italic</t.Content>
          </Tooltip>
          <Tooltip @name="own" @delayDuration={{0}} as |t|>
            <t.Trigger>Own</t.Trigger>
            <t.Content>Own</t.Content>
          </Tooltip>
        </TooltipProvider>
      </template>,
    )
    const bold = new TooltipHarness('bold')
    const italic = new TooltipHarness('italic')
    await new ProviderPageHarness().locate('provider').should.not.be.absent()

    const started = performance.now()
    await bold.hover()
    // the provider’s delay
    await the(performance.now() - started >= 55).should.be.true()
    await bold.read('state').should.equal('delayed-open')
    await bold.unhover()
    await bold.read('isOpen').should.be.false()

    await italic.hover()
    // within the skip delay, at once
    await italic.read('state').should.equal('instant-open')
    await italic.unhover()

    await sleep(250)
    await bold.hover()
    // after it, with the delay again
    await bold.read('state').should.equal('delayed-open')
    await bold.unhover()
    await a11yAudit()
  })

  test('a controlled tooltip whose open is refused doesn’t skip the next one’s delay', async function () {
    const refuse = () => {}
    await render(
      <template>
        <TooltipProvider @delayDuration={{60}} @skipDelayDuration={{200}}>
          <Tooltip @name="refused" @open={{false}} @onOpenChange={{refuse}} as |t|>
            <t.Trigger>Refused</t.Trigger>
            <t.Content>Refused</t.Content>
          </Tooltip>
          <Tooltip @name="next" as |t|>
            <t.Trigger>Next</t.Trigger>
            <t.Content>Next</t.Content>
          </Tooltip>
        </TooltipProvider>
      </template>,
    )
    const refused = new TooltipHarness('refused')
    const next = new TooltipHarness('next')
    await refused.focus()
    // its parent kept it closed
    await refused.read('isOpen').should.be.false()
    await refused.blur()
    await next.hover()
    // nothing opened, so the delay still applies
    await next.read('state').should.equal('delayed-open')
    await next.unhover()
    await a11yAudit()
  })

  test('its state can be controlled', async function () {
    const state = new State()
    await render(
      <template>
        <Tooltip @open={{state.open}} @onOpenChange={{state.setOpen}} as |t|>
          <t.Trigger>Trigger</t.Trigger>
          <t.Content>Tip</t.Content>
        </Tooltip>
      </template>,
    )
    const tooltip = new TooltipHarness()
    await tooltip.focus()
    await the(state.changes).should.eql([true])
    await tooltip.read('isOpen').should.be.true()
    state.open = false
    await settled()
    await tooltip.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the trigger can be your own element', async function () {
    await render(
      <template>
        <Tooltip @delayDuration={{0}} as |t|>
          <span tabindex="0" {{t.trigger}}>
            <button type="button" disabled>Disabled</button>
          </span>
          <t.Content>This feature is currently unavailable</t.Content>
        </Tooltip>
      </template>,
    )
    const tooltip = new TooltipHarness()
    await tooltip.tagNameOf('trigger').should.equal('span')
    await tooltip.hover()
    await tooltip.read('isOpen').should.be.true()
    await tooltip.read('text').should.equal('This feature is currently unavailable')
    await a11yAudit()
  })
})

module('Integration | primitives | tooltip | placement, CSS anchor positioning', function (hooks) {
  setupRenderingTest(hooks)
  placementTests(hooks)
})

module('Integration | primitives | tooltip | placement, Floating UI', function (hooks) {
  setupRenderingTest(hooks)
  setupAnchorFallback(hooks)
  placementTests(hooks)
})

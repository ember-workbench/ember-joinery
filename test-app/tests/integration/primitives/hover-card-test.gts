import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { HoverCard } from '@ember-joinery/primitives/hover-card'
import {
  HoverCardHarness,
  placementOf,
  setupAnchorFallback,
  the,
  type TestHooks,
} from '@ember-joinery/test-support'
import { Card } from 'test-app/tests/helpers/harnesses/primitives/hover-card'

/** Fixed sizes, and none of the browser's popover border or padding, so edges line up. */
const Styles = <template>
  <style>
    .hc-stage {
      position: fixed;
      top: 200px;
      left: 300px;
    }
    .hc-trigger {
      display: inline-block;
      width: 60px;
      height: 20px;
    }
    .hc-content {
      width: 120px;
      height: 60px;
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

/** Asserts that two edges are 1px apart or less. */
async function near(actual: number, expected: number) {
  await the(Math.abs(actual - expected) <= 1).should.be.true()
}

function placementTests(hooks: TestHooks) {
  void hooks

  test('it goes below its trigger by default, and on the side asked for', async function () {
    await render(
      <template>
        <Styles />
        <div class="hc-stage">
          <HoverCard @defaultOpen={{true}} as |h|>
            <h.Trigger href="#nextjs" class="hc-trigger">@nextjs</h.Trigger>
            <h.Content class="hc-content">The React Framework</h.Content>
          </HoverCard>
        </div>
      </template>,
    )
    const card = new HoverCardHarness()
    // below, touching it
    await near((await card.boxOf('content')).top, (await card.boxOf('trigger')).bottom)
    await the(placementOf(card.content!)).should.eql({ side: 'bottom', align: 'center' })

    await render(
      <template>
        <Styles />
        <div class="hc-stage">
          <HoverCard @defaultOpen={{true}} as |h|>
            <h.Trigger href="#nextjs" class="hc-trigger">@nextjs</h.Trigger>
            <h.Content class="hc-content" @side="top" @align="start" @sideOffset={{4}}>
              The React Framework
            </h.Content>
          </HoverCard>
        </div>
      </template>,
    )
    // above, 4px off
    await near((await card.boxOf('content')).bottom, (await card.boxOf('trigger')).top - 4)
    // at the start
    await near((await card.boxOf('content')).left, (await card.boxOf('trigger')).left)
    await a11yAudit()
  })
}

module('Integration | primitives | hover-card', function (hooks) {
  setupRenderingTest(hooks)

  test('resting the pointer on the trigger opens it after the open delay; leaving closes it after the close delay', async function () {
    await render(
      <template>
        <HoverCard @openDelay={{40}} @closeDelay={{40}} as |h|>
          <h.Trigger href="#nextjs">@nextjs</h.Trigger>
          <h.Content>
            The React Framework – created and maintained by
            <a href="#vercel">@vercel</a>.
          </h.Content>
        </HoverCard>
      </template>,
    )
    const card = new Card()
    // an <a>, as Radix’s
    await card.tagNameOf('trigger').should.equal('a')
    await card.attributeOf('trigger', 'data-state').should.equal('closed')
    await card.read('isOpen').should.be.false()

    let started = performance.now()
    await card.hover()
    // it waited for the open delay
    await the(performance.now() - started >= 35).should.be.true()
    await card.read('isOpen').should.be.true()
    // in the top layer
    await card.read('isShown').should.be.true()
    await card.attributeOf('content', 'data-state').should.equal('open')
    await card.attributeOf('content', 'role').should.be.null()
    // its links are out of the tab order
    await card.attributeOf('link', 'tabindex').should.equal('-1')
    // Radix’s custom properties, for upstream’s classes
    await the(
      Boolean(card.content!.style.getPropertyValue('--radix-hover-card-content-transform-origin')),
    ).should.be.true()
    await a11yAudit()

    started = performance.now()
    await card.unhover()
    // it waited for the close delay
    await the(performance.now() - started >= 35).should.be.true()
    await card.read('isOpen').should.be.false()
    await card.read('content').should.be.null()
    await a11yAudit()
  })

  test('the pointer can move onto the card, and leaving it closes it', async function () {
    await render(
      <template>
        <HoverCard @openDelay={{0}} @closeDelay={{50}} as |h|>
          <h.Trigger href="#nextjs">@nextjs</h.Trigger>
          <h.Content>The React Framework</h.Content>
        </HoverCard>
      </template>,
    )
    const card = new HoverCardHarness()
    await card.hover()
    await card.hoverContent()
    // on the card, it stays open
    await card.read('isOpen').should.be.true()
    await card.unhoverContent()
    // off it, it closes
    await card.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a press held inside the card keeps it open when the pointer leaves', async function () {
    await render(
      <template>
        <HoverCard @openDelay={{0}} @closeDelay={{0}} as |h|>
          <h.Trigger href="#nextjs">@nextjs</h.Trigger>
          <h.Content>The React Framework</h.Content>
        </HoverCard>
      </template>,
    )
    const card = new Card()
    await card.hover()
    await card.hoverContent()
    await card.pressContent()
    await card.unhoverContent()
    // held, it stays open
    await card.read('isOpen').should.be.true()
    await card.release()
    await card.hoverContent()
    await card.unhoverContent()
    // released, leaving closes it
    await card.read('isOpen').should.be.false()
  })

  test('focus opens it and blur closes it; Escape and a press outside close it at once', async function () {
    await render(
      <template>
        <HoverCard @openDelay={{0}} @closeDelay={{0}} as |h|>
          <h.Trigger href="#nextjs">@nextjs</h.Trigger>
          <h.Content>The React Framework</h.Content>
        </HoverCard>
      </template>,
    )
    const card = new HoverCardHarness()
    await card.focus()
    // focus opens it
    await card.read('isOpen').should.be.true()
    await card.blur()
    // blur closes it
    await card.read('isOpen').should.be.false()

    await card.focus()
    await card.pressEscape()
    // Escape
    await card.read('isOpen').should.be.false()

    await card.hover()
    await card.read('isOpen').should.be.true()
    await card.pressOutside()
    // a press outside
    await card.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a touch doesn’t open it', async function () {
    await render(
      <template>
        <HoverCard @openDelay={{0}} as |h|>
          <h.Trigger href="#nextjs">@nextjs</h.Trigger>
          <h.Content>The React Framework</h.Content>
        </HoverCard>
      </template>,
    )
    const card = new HoverCardHarness()
    await card.hover({ pointerType: 'touch' })
    await card.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('its state can be controlled', async function () {
    const state = new State()
    await render(
      <template>
        <HoverCard @open={{state.open}} @onOpenChange={{state.setOpen}} @openDelay={{0}} as |h|>
          <h.Trigger href="#nextjs">@nextjs</h.Trigger>
          <h.Content>The React Framework</h.Content>
        </HoverCard>
      </template>,
    )
    const card = new HoverCardHarness()
    await card.hover()
    await the(state.changes).should.eql([true])
    await card.read('isOpen').should.be.true()
    state.open = false
    await settled()
    await card.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the trigger can be your own element', async function () {
    await render(
      <template>
        <HoverCard @openDelay={{0}} as |h|>
          <button type="button" {{h.trigger}}>Hover Here</button>
          <h.Content>The React Framework</h.Content>
        </HoverCard>
      </template>,
    )
    const card = new HoverCardHarness()
    await card.tagNameOf('trigger').should.equal('button')
    await card.hover()
    await card.read('isOpen').should.be.true()
    await card.read('text').should.equal('The React Framework')
    await a11yAudit()
  })
})

module(
  'Integration | primitives | hover-card | placement, CSS anchor positioning',
  function (hooks) {
    setupRenderingTest(hooks)
    placementTests(hooks)
  },
)

module('Integration | primitives | hover-card | placement, Floating UI', function (hooks) {
  setupRenderingTest(hooks)
  setupAnchorFallback(hooks)
  placementTests(hooks)
})

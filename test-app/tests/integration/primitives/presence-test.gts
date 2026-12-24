import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { part } from '@ember-joinery/primitives/part'
import { Presence } from '@ember-joinery/primitives/presence'
import {
  FxPrimitiveDisclosure,
  FxPrimitiveDisclosureHarness,
} from 'test-app/tests/fixtures/primitives/disclosure'
import { PresenceFixture } from 'test-app/tests/helpers/harnesses/primitives/presence'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new PresenceFixture(id)

/** Enter and exit animations keyed off data-state, as shadcn's styles do. */
const Animations = <template>
  <style>
    @keyframes test-enter {
      from {
        opacity: 0;
      }
      to {
        opacity: 1;
      }
    }
    @keyframes test-exit {
      from {
        opacity: 1;
      }
      to {
        opacity: 0;
      }
    }
    .animated[data-state="open"] {
      animation: test-enter 40ms;
    }
    .animated[data-state="closed"] {
      animation: test-exit 150ms;
    }
    .same[data-state] {
      animation: test-enter 150ms;
    }
    .hidden-when-closed[data-state="closed"] {
      display: none;
      animation: test-exit 150ms;
    }
  </style>
</template>

class State {
  @tracked open = true
}

const wait = (ms: number) => new Promise(resolve => setTimeout(resolve, ms))

module('Integration | primitives | presence', function (hooks) {
  setupRenderingTest(hooks)

  test('without an exit animation, the content goes at once', async function () {
    const state = new State()
    await render(
      <template>
        <Presence @present={{state.open}} as |presence|>
          <div
            data-test-content
            {{presence.ref}}
            data-state={{if state.open "open" "closed"}}
          >Hi</div>
        </Presence>
      </template>,
    )
    await fixture('content').read('exists').should.be.true()

    state.open = false
    await settled()
    await fixture('content').read('exists').should.be.false()

    state.open = true
    await settled()
    // it comes back
    await fixture('content').read('exists').should.be.true()
    await a11yAudit()
  })

  test('it keeps the content through its exit animation', async function () {
    const state = new State()
    await render(
      <template>
        <Animations />
        <Presence @present={{state.open}} as |presence|>
          <div
            data-test-content
            class="animated"
            {{presence.ref}}
            data-state={{if state.open "open" "closed"}}
          >Hi</div>
        </Presence>
      </template>,
    )
    await wait(60)

    state.open = false
    const closed = performance.now()
    await rerender()
    // still rendered while it animates out
    await fixture('content').read('exists').should.be.true()
    await fixture('content').attributeOf('element', 'data-state').should.equal('closed')

    await settled()
    // gone once the animation ends
    await fixture('content').read('exists').should.be.false()
    const elapsed = performance.now() - closed
    // it waited for the 150ms animation
    await the(elapsed).should.not.be.below(140)
    await a11yAudit()
  })

  test('ref can come before the modifier that sets data-state', async function () {
    const state = new State()
    // A part modifier sets data-state, as Joinery's components do, after ref in template order.
    const content = part(() => ({ attributes: { 'data-state': state.open ? 'open' : 'closed' } }))
    await render(
      <template>
        <Animations />
        <Presence @present={{state.open}} as |presence|>
          <div data-test-content class="animated" {{presence.ref}} {{content}}>Hi</div>
        </Presence>
      </template>,
    )
    await wait(60)

    state.open = false
    const closed = performance.now()
    await rerender()
    // still rendered while it animates out
    await fixture('content').read('exists').should.be.true()

    await settled()
    await fixture('content').read('exists').should.be.false()
    const elapsed = performance.now() - closed
    // it waited for the 150ms animation
    await the(elapsed).should.not.be.below(140)

    state.open = true
    await settled()
    await wait(60)
    state.open = false
    await rerender()
    // reopened and closed again, it waits again
    await fixture('content').read('exists').should.be.true()
    await settled()
    await fixture('content').read('exists').should.be.false()
    await a11yAudit()
  })

  test('opening again during the exit keeps the content', async function () {
    const state = new State()
    await render(
      <template>
        <Animations />
        <Presence @present={{state.open}} as |presence|>
          <div
            data-test-content
            class="animated"
            {{presence.ref}}
            data-state={{if state.open "open" "closed"}}
          >Hi</div>
        </Presence>
      </template>,
    )
    await wait(60)
    state.open = false
    await rerender()
    const element = fixture('content').element

    state.open = true
    await settled()
    await wait(200)
    await settled()
    // the cancelled exit removed nothing
    await fixture('content').read('exists').should.be.true()
    // and the element was kept, not re-made
    await the(fixture('content').element).should.equal(element)
    await fixture('content').attributeOf('element', 'data-state').should.equal('open')
    await a11yAudit()
  })

  test('the same animation open and closed is not an exit animation', async function () {
    const state = new State()
    await render(
      <template>
        <Animations />
        <Presence @present={{state.open}} as |presence|>
          <div
            data-test-content
            class="same"
            {{presence.ref}}
            data-state={{if state.open "open" "closed"}}
          >Hi</div>
        </Presence>
      </template>,
    )
    state.open = false
    await rerender()
    await Promise.resolve()
    await rerender()
    // removed in the same task
    await fixture('content').read('exists').should.be.false()
    await a11yAudit()
  })

  test('hidden content is removed without waiting', async function () {
    const state = new State()
    await render(
      <template>
        <Animations />
        <Presence @present={{state.open}} as |presence|>
          <div
            data-test-content
            class="hidden-when-closed"
            {{presence.ref}}
            data-state={{if state.open "open" "closed"}}
          >Hi</div>
        </Presence>
      </template>,
    )
    state.open = false
    await rerender()
    await Promise.resolve()
    await rerender()
    await fixture('content').read('exists').should.be.false()
    await a11yAudit()
  })

  test('without a ref there is nothing to wait for', async function () {
    const state = new State()
    await render(
      <template>
        <Animations />
        <Presence @present={{state.open}}>
          <div
            data-test-content
            class="animated"
            data-state={{if state.open "open" "closed"}}
          >Hi</div>
        </Presence>
      </template>,
    )
    state.open = false
    await rerender()
    await fixture('content').read('exists').should.be.false()
    await a11yAudit()
  })

  test('@forceMount keeps it rendered, and it starts absent when not present', async function () {
    const state = new State()
    state.open = false
    await render(
      <template>
        <Presence @present={{state.open}} as |presence|>
          <p data-test-lazy {{presence.ref}}>Lazy {{if presence.isPresent "shown" "leaving"}}</p>
        </Presence>
        <Presence @present={{state.open}} @forceMount={{true}} as |presence|>
          <p
            data-test-forced
            {{presence.ref}}
            hidden={{if presence.isPresent false true}}
          >Forced</p>
        </Presence>
      </template>,
    )
    // not rendered until present
    await fixture('lazy').read('exists').should.be.false()
    await fixture('forced').read('exists').should.be.true()
    await fixture('forced').read('isVisible').should.be.false()

    state.open = true
    await settled()
    await fixture('lazy').textOf().should.equal('Lazy shown')
    await fixture('forced').read('isVisible').should.be.true()

    state.open = false
    await settled()
    await fixture('lazy').read('exists').should.be.false()
    // force-mounted content stays
    await fixture('forced').read('exists').should.be.true()
    await a11yAudit()
  })

  test('isExiting is true while force-mounted content animates out', async function () {
    const state = new State()
    await render(
      <template>
        <Animations />
        <Presence @present={{state.open}} @forceMount={{true}} as |presence|>
          <div
            data-test-content
            class="animated"
            hidden={{if state.open false (if presence.isExiting false true)}}
            data-exiting={{if presence.isExiting "true" "false"}}
            {{presence.ref}}
            data-state={{if state.open "open" "closed"}}
          >Hi</div>
        </Presence>
      </template>,
    )
    // not while present
    await fixture('content').attributeOf('element', 'data-exiting').should.equal('false')
    await wait(60)

    state.open = false
    await rerender()
    // on its way out
    await fixture('content').attributeOf('element', 'data-exiting').should.equal('true')
    await fixture('content').read('isVisible').should.be.true()

    await settled()
    // once the animation ends
    await fixture('content').attributeOf('element', 'data-exiting').should.equal('false')
    // force-mounted, it stays
    await fixture('content').read('exists').should.be.true()
    await fixture('content').read('isVisible').should.be.false()

    state.open = true
    await rerender()
    await fixture('content').attributeOf('element', 'data-exiting').should.equal('false')
    await fixture('content').read('isVisible').should.be.true()
    await settled()
    await a11yAudit()
  })

  test('isExiting starts false, and without an animation it never turns true', async function () {
    const state = new State()
    state.open = false
    await render(
      <template>
        <Presence @present={{state.open}} @forceMount={{true}} as |presence|>
          <p
            data-test-forced
            {{presence.ref}}
            data-exiting={{if presence.isExiting "true" "false"}}
          >
            Forced
          </p>
        </Presence>
      </template>,
    )
    await fixture('forced').attributeOf('element', 'data-exiting').should.equal('false')

    state.open = true
    await settled()
    state.open = false
    await settled()
    // it went at once
    await fixture('forced').attributeOf('element', 'data-exiting').should.equal('false')
    await a11yAudit()
  })

  test('a component part animates out through Presence', async function () {
    await render(
      <template>
        <Animations />
        <FxPrimitiveDisclosure @defaultOpen={{true}} as |d|>
          <d.Trigger>Details</d.Trigger>
          <d.Content class="animated">The details.</d.Content>
        </FxPrimitiveDisclosure>
      </template>,
    )
    const disclosure = new FxPrimitiveDisclosureHarness()
    await disclosure.attributeOf('content', 'data-state').should.equal('open')
    await wait(60)

    await disclosure.toggle()
    await disclosure.read('isOpen').should.be.false()
    // the harness waited for the exit animation
    await disclosure.read('content').should.be.null()
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  REMOVED_SCROLLBAR_SIZE,
  SCROLL_LOCKED,
  isScrollLocked,
  lockScroll,
  scrollLock,
} from '@ember-joinery/primitives/scroll-lock'
import { the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { BodyHarness } from 'test-app/tests/helpers/harnesses/primitives/scroll-lock'

/** The test's own element with `data-test-<id>`. */
const element = (id: string) => new FixtureHarness(id).element

/** A wheel turned over an element; returns whether the page cancelled it. */
function wheel(element: Element, deltaY: number, init: { ctrlKey?: boolean } = {}): boolean {
  const event = new WheelEvent('wheel', { deltaY, bubbles: true, cancelable: true, ...init })
  element.dispatchEvent(event)
  return event.defaultPrevented
}

/** A finger dragged over an element from one height to another; whether the move was cancelled. */
function drag(element: Element, fromY: number, toY: number): boolean {
  const touch = (clientY: number) =>
    new Touch({ identifier: 1, target: element, clientX: 10, clientY })
  const start = touch(fromY)
  element.dispatchEvent(
    new TouchEvent('touchstart', {
      bubbles: true,
      cancelable: true,
      touches: [start],
      changedTouches: [start],
    }),
  )
  const end = touch(toY)
  const move = new TouchEvent('touchmove', {
    bubbles: true,
    cancelable: true,
    touches: [end],
    changedTouches: [end],
  })
  element.dispatchEvent(move)
  return move.defaultPrevented
}

module('Integration | primitives | scroll-lock', function (hooks) {
  setupRenderingTest(hooks)

  // A text selection someone left would count as a drag that selects, not a scroll.
  hooks.beforeEach(() => document.getSelection()?.removeAllRanges())

  test('lockScroll takes the scrollbar away and puts everything back', async function () {
    await render(
      <template>
        <p data-test-page>Page</p>
      </template>,
    )
    const body = document.body
    body.style.setProperty('margin-right', '3px')
    const gap = Math.max(0, window.innerWidth - document.documentElement.clientWidth)

    const lock = lockScroll(document)
    await the(isScrollLocked()).should.be.true()
    await new BodyHarness().attributeOf('element', SCROLL_LOCKED).should.equal('1')
    await the(body.style.getPropertyValue('overflow')).should.equal('hidden')
    await the(body.style.getPropertyPriority('overflow')).should.equal('important')
    // the margin makes up for the scrollbar
    await the(body.style.getPropertyValue('margin-right')).should.equal(`${3 + gap}px`)
    await the(body.style.getPropertyValue(REMOVED_SCROLLBAR_SIZE)).should.equal(`${gap}px`)

    lock.release()
    await the(isScrollLocked()).should.be.false()
    await new BodyHarness().attributeOf('element', SCROLL_LOCKED).should.be.null()
    await the(body.style.getPropertyValue('overflow')).should.equal('')
    // its own came back
    await the(body.style.getPropertyValue('margin-right')).should.equal('3px')
    await the(body.style.getPropertyValue(REMOVED_SCROLLBAR_SIZE)).should.equal('')
    lock.release()
    // releasing twice does nothing
    await the(isScrollLocked()).should.be.false()
    body.style.removeProperty('margin-right')
    await a11yAudit()
  })

  test('locks stack, and the page scrolls again when the last ends', async function () {
    await render(
      <template>
        <p>Page</p>
      </template>,
    )
    const first = lockScroll(document)
    const second = lockScroll(document)
    const body = new BodyHarness()
    await body.attributeOf('element', SCROLL_LOCKED).should.equal('2')
    first.release()
    await body.attributeOf('element', SCROLL_LOCKED).should.equal('1')
    await the(document.body.style.getPropertyValue('overflow')).should.equal('hidden')
    second.release()
    await body.attributeOf('element', SCROLL_LOCKED).should.be.null()
    await a11yAudit()
  })

  test('a wheel does nothing outside its shards, and scrolls inside them to their ends', async function () {
    await render(
      <template>
        <p data-test-page>Page</p>
        <div data-test-panel style="height: 50px; overflow-y: auto" tabindex="0">
          <div data-test-long style="height: 500px">Long</div>
        </div>
        <div data-test-short style="height: 50px; overflow-y: auto" tabindex="0">Short</div>
      </template>,
    )
    const panel = element('panel')
    const lock = lockScroll(document, { inside: [panel, element('short')] })

    // outside: cancelled
    await the(wheel(element('page'), 100)).should.be.true()
    // inside, with room below: it scrolls
    await the(wheel(element('long'), 100)).should.be.false()
    // at the top, scrolling up: cancelled, so the page stays
    await the(wheel(panel, -100)).should.be.true()
    panel.scrollTop = panel.scrollHeight
    // with room above: it scrolls
    await the(wheel(panel, -100)).should.be.false()
    // at the bottom, scrolling down: cancelled
    await the(wheel(panel, 100)).should.be.true()
    // a shard with nothing to scroll: cancelled
    await the(wheel(element('short'), 100)).should.be.true()
    // a pinch still zooms
    await the(wheel(element('page'), 100, { ctrlKey: true })).should.be.false()

    lock.update({ inside: [panel], allowPinchZoom: false })
    // unless it may not
    await the(wheel(element('page'), 100, { ctrlKey: true })).should.be.true()

    lock.release()
    // released: nothing is cancelled
    await the(wheel(element('page'), 100)).should.be.false()
    await a11yAudit()
  })

  test('a finger does the same', async function () {
    await render(
      <template>
        <p data-test-page>Page</p>
        <div data-test-panel style="height: 50px; overflow-y: auto" tabindex="0">
          <div style="height: 500px">Long</div>
        </div>
      </template>,
    )
    const panel = element('panel')
    const lock = lockScroll(document, { inside: () => [panel] })
    // outside: cancelled
    await the(drag(element('page'), 100, 50)).should.be.true()
    // a drag up scrolls the panel down
    await the(drag(panel, 100, 50)).should.be.false()
    // at the top, a drag down is cancelled
    await the(drag(panel, 50, 100)).should.be.true()
    document.getSelection()!.selectAllChildren(panel)
    // but a drag that selects text in it is left alone
    await the(drag(panel, 50, 100)).should.be.false()
    document.getSelection()!.removeAllRanges()
    lock.release()
    await a11yAudit()
  })

  test('the newest lock decides what scrolls', async function () {
    await render(
      <template>
        <div data-test-a style="height: 50px; overflow-y: auto" tabindex="0"><div
            style="height: 500px"
          ></div></div>
        <div data-test-b style="height: 50px; overflow-y: auto" tabindex="0"><div
            style="height: 500px"
          ></div></div>
      </template>,
    )
    const a = element('a')
    const b = element('b')
    const under = lockScroll(document, { inside: [a] })
    const over = lockScroll(document, { inside: [b] })
    // the lock underneath's shard doesn't scroll
    await the(wheel(a, 100)).should.be.true()
    // the newest lock's does
    await the(wheel(b, 100)).should.be.false()
    over.release()
    // once it ends, the one underneath decides again
    await the(wheel(a, 100)).should.be.false()
    under.release()
    await a11yAudit()
  })

  test('{{scrollLock}} locks while its element is rendered; the element and its shards scroll', async function () {
    class State {
      @tracked shown = true
      @tracked enabled = true
    }
    const state = new State()
    // Read when a wheel turns, so the panel can render after the lock starts.
    const shards = () => [element('panel')]
    await render(
      <template>
        <div data-test-panel style="height: 50px; overflow-y: auto" tabindex="0">
          <div style="height: 500px">Long</div>
        </div>
        {{#if state.shown}}
          <div
            data-test-overlay
            style="height: 50px; overflow-y: auto"
            tabindex="0"
            {{scrollLock inside=shards enabled=state.enabled}}
          ><div style="height: 500px">Long</div></div>
        {{/if}}
      </template>,
    )
    await the(isScrollLocked()).should.be.true()
    // its own element scrolls
    await the(wheel(element('overlay'), 100)).should.be.false()
    // and so do its shards
    await the(wheel(element('panel'), 100)).should.be.false()
    await the(wheel(document.body, 100)).should.be.true()

    state.enabled = false
    await settled()
    // enabled=false lifts it
    await the(isScrollLocked()).should.be.false()
    state.enabled = true
    await settled()
    await the(isScrollLocked()).should.be.true()

    state.shown = false
    await settled()
    // gone with its element
    await the(isScrollLocked()).should.be.false()
    await a11yAudit()
  })
})

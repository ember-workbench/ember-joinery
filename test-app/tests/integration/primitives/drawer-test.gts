import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled, waitUntil } from '@ember/test-helpers'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Drawer, type SnapPoint } from '@ember-joinery/primitives/drawer'
import {
  DialogHarness,
  DrawerHarness,
  pressEscape,
  pressOutside,
  tab,
  the,
} from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { HandleDrawerHarness } from 'test-app/tests/helpers/harnesses/primitives/drawer'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** Lays a headless drawer out against its edge, as an app's own CSS would. */
const PanelStyles = <template>
  <style>
    .panel {
      position: fixed;
      margin: 0;
      padding: 0;
      border: 0;
      background: white;
      color: black;
    }
    .panel[data-vaul-drawer-direction="bottom"] {
      inset: auto 0 0 0;
      height: 300px;
    }
    .panel[data-vaul-drawer-direction="top"] {
      inset: 0 0 auto 0;
      height: 300px;
    }
    .panel[data-vaul-drawer-direction="left"] {
      inset-block: 0;
      inset-inline: 0 auto;
      width: 300px;
    }
    .panel[data-vaul-drawer-direction="right"] {
      inset-block: 0;
      inset-inline: auto 0;
      width: 300px;
    }
    .panel.tall {
      height: 100vh;
    }
    .shade {
      position: fixed;
      inset: 0;
      background: rgb(0 0 0 / 0.4);
    }
    .scroller {
      height: 100px;
      overflow: auto;
    }
    .scroller > div {
      height: 400px;
    }
  </style>
</template>

class State {
  @tracked open = false
  @tracked snapPoint: SnapPoint | null = 0.25
  changes: unknown[] = []
  setOpen = (open: boolean) => {
    this.changes.push(open)
    this.open = open
  }
  setSnapPoint = (snapPoint: SnapPoint | null) => {
    this.changes.push(snapPoint)
    this.snapPoint = snapPoint
  }
}

const wait = (ms: number) => new Promise<void>(resolve => setTimeout(resolve, ms))

/** The `scale()` an element's inline transform starts with, or `NaN`. */
function scaleOf(element: HTMLElement): number {
  return Number(/^scale\(([\d.]+)\)/.exec(element.style.transform)?.[1] ?? NaN)
}

module('Integration | primitives | drawer', function (hooks) {
  setupRenderingTest(hooks)

  test("closed, it renders its trigger, as a Dialog's, and no box of its own", async function (assert) {
    await render(
      <template>
        <Drawer @name="goal" as |d|>
          <d.Trigger>Open Drawer</d.Trigger>
          <d.Overlay />
          <d.Content><d.Title>Move Goal</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness('goal')
    // no box
    await the(getComputedStyle(drawer.element).display).should.equal('contents')
    await drawer.attributeOf('element', 'data-test-jn').should.equal('drawer')
    await drawer.tagNameOf('trigger').should.equal('button')
    await drawer.attributeOf('trigger', 'aria-haspopup').should.equal('dialog')
    await drawer.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await drawer.attributeOf('trigger', 'data-slot').should.equal('drawer-trigger')
    await drawer.read('isOpen').should.be.false()
    await drawer.read('content').should.be.null()
    assert.throws(
      () => new DialogHarness('goal').element,
      /is a "drawer"; this harness drives "dialog"/,
      'a DialogHarness says it is pointed at a drawer',
    )
    await a11yAudit()
  })

  test("open, its content is a modal dialog in the top layer, with vaul's attributes", async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer @name="goal" as |d|>
          <d.Trigger>Open Drawer</d.Trigger>
          <d.Overlay class="shade" />
          <d.Content class="panel">
            <d.Handle />
            <d.Title>Move Goal</d.Title>
            <d.Description>Set your daily activity goal.</d.Description>
            <button type="button" data-test-submit>Submit</button>
            <d.Close>Cancel</d.Close>
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness('goal')
    await drawer.open()

    await drawer.read('isOpen').should.be.true()
    await drawer.read('isModal').should.be.true()
    await drawer.read('isInTopLayer').should.be.true()
    await drawer.read('role').should.equal('dialog')
    await drawer.read('label').should.equal('Move Goal')
    await drawer.read('descriptionText').should.equal('Set your daily activity goal.')
    await drawer.attributeOf('content', 'data-slot').should.equal('drawer-content')
    await drawer.attributeOf('content', 'data-vaul-drawer').should.equal('')
    // from the bottom by default
    await drawer.attributeOf('content', 'data-vaul-drawer-direction').should.equal('bottom')
    await drawer.attributeOf('content', 'data-vaul-snap-points').should.equal('false')
    await drawer.attributeOf('content', 'data-vaul-delayed-snap-points').should.equal('false')
    await drawer.attributeOf('content', 'data-vaul-animate').should.equal('true')
    await drawer.attributeOf('content', 'data-state').should.equal('open')
    // no snap points
    await drawer.attributeOf('content', 'data-snap-point').should.be.null()
    await drawer.read('direction').should.equal('bottom')
    await drawer.attributeOf('overlay', 'data-slot').should.equal('drawer-overlay')
    await drawer.attributeOf('overlay', 'data-vaul-overlay').should.equal('')
    await drawer.attributeOf('overlay', 'data-vaul-snap-points-overlay').should.equal('true')
    await drawer.attributeOf('handle', 'data-vaul-handle').should.equal('')
    await drawer.attributeOf('handle', 'aria-hidden').should.equal('true')
    await drawer.attributeOf('handle', 'data-vaul-drawer-visible').should.equal('true')
    await new HandleDrawerHarness().locate('hitArea').should.not.be.absent()
    // vaul's CSS slides it in
    await drawer.styleOf('content', 'animation-name').should.equal('slideFromBottom')
    // focus goes to the drawer itself, as vaul leaves it
    await drawer.isFocusedAt('content').should.be.true()
    await tab()
    // Tab goes on to its first button
    await fixture('submit').isFocusedAt().should.be.true()
    await a11yAudit()

    await drawer.locate(drawer.part('close')).click()
    // its Close closes it
    await drawer.read('isOpen').should.be.false()
    // gone once it has slid out
    await drawer.read('content').should.be.null()
    // focus is back on the trigger
    await drawer.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('@autoFocus moves focus to its first focusable element, as a Dialog does', async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer @autoFocus={{true}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content class="panel">
            <d.Title>Profile</d.Title>
            <input aria-label="Name" data-test-name />
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await fixture('name').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('Escape and a press on the overlay close it; @open and @onOpenChange control it', async function () {
    const state = new State()
    await render(
      <template>
        <PanelStyles />
        <Drawer @open={{state.open}} @onOpenChange={{state.setOpen}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay class="shade" />
          <d.Content class="panel"><d.Title>Controlled</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await the(state.changes).should.eql([true])
    await drawer.pressEscape()
    // Escape closes it
    await drawer.read('isOpen').should.be.false()
    await drawer.open()
    await drawer.pressOutside()
    // a press on the overlay closes it
    await drawer.read('isOpen').should.be.false()
    await the(state.changes).should.eql([true, false, true, false])

    state.open = true
    await settled()
    // and @open opens it
    await drawer.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('@dismissible={{false}}: nothing of its own closes it, but you can', async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer @dismissible={{false}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay class="shade" />
          <d.Content class="panel">
            <d.Title>Stays</d.Title>
            <d.Close>Close</d.Close>
            <button type="button" data-test-done {{on "click" (fn d.setOpen false)}}>Done</button>
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.afterOpening()
    await drawer.pressEscape()
    // not Escape
    await drawer.read('isOpen').should.be.true()
    await drawer.pressOutside()
    // not a press outside
    await drawer.read('isOpen').should.be.true()
    await drawer.locate(drawer.part('close')).click()
    // not its Close
    await drawer.read('isOpen').should.be.true()
    await drawer.drag(250)
    // not a drag
    await drawer.read('isOpen').should.be.true()
    // and it doesn't move
    await drawer.read('offset').should.equal(0)
    await fixture('done').locate().click()
    // setOpen closes it
    await drawer.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a drag down moves it with the pointer, and a long one closes it', async function () {
    const drags: number[] = []
    const releases: boolean[] = []
    const onDrag = (_: PointerEvent, percentage: number) => drags.push(percentage)
    const onRelease = (_: PointerEvent, open: boolean) => releases.push(open)
    await render(
      <template>
        <PanelStyles />
        <Drawer @onDrag={{onDrag}} @onRelease={{onRelease}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay class="shade" />
          <d.Content class="panel"><d.Title>Drag me</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.afterOpening()

    await drawer.drag(40)
    // a short, slow drag leaves it open
    await drawer.read('isOpen').should.be.true()
    await the(releases).should.eql([true])
    // onDrag heard it
    await the(drags.length > 0).should.be.true()
    // with how far toward closed (40 of its 300px)
    await the(Math.abs(drags.at(-1)! - 40 / 300) < 0.01).should.be.true()
    drawer.finishAnimations()
    // and it springs back
    await drawer.read('offset').should.equal(0)
    await drawer.styleOf('overlay', 'opacity').should.equal('1')

    await drawer.drag(120)
    // past a quarter of its height, it closes
    await drawer.read('isOpen').should.be.false()
    await the(releases).should.eql([true, false])
    await drawer.read('content').should.be.null()
    await a11yAudit()
  })

  test('while dragged it follows the pointer, fades its overlay, and has vaul-dragging', async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay class="shade" />
          <d.Content class="panel"><d.Title>Drag me</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.afterOpening()
    const content = drawer.content!
    const rect = content.getBoundingClientRect()
    const init = (y: number) => ({
      bubbles: true,
      clientX: rect.left + 10,
      clientY: y,
      pointerId: 1,
      pointerType: 'mouse',
      isPrimary: true,
    })
    content.dispatchEvent(new PointerEvent('pointerdown', init(rect.top + 10)))
    content.dispatchEvent(new PointerEvent('pointermove', init(rect.top + 40)))
    content.dispatchEvent(new PointerEvent('pointermove', init(rect.top + 70)))
    await settled()
    await drawer.read('isDragging').should.be.true()
    await drawer.classesOf(content).should.include('vaul-dragging')
    // moved down with the pointer
    await drawer.read('offset').should.equal(60)
    await drawer.styleOf('overlay', 'opacity').should.equal(String(1 - 60 / 300))
    content.dispatchEvent(new PointerEvent('pointerup', init(rect.top + 70)))
    await settled()
    await drawer.read('isDragging').should.be.false()
    await drawer.classesOf(content).should.not.include('vaul-dragging')
    await a11yAudit()
  })

  test('a fast flick closes it, and a drag the other way springs back', async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content class="panel"><d.Title>Flick me</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.afterOpening()
    await drawer.drag(-60)
    // dragged up, it stays open
    await drawer.read('isOpen').should.be.true()
    drawer.finishAnimations()
    await drawer.read('offset').should.equal(0)

    await drawer.swipe(40)
    // a flick, short but fast, closes it
    await drawer.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('for a moment after it opens, a drawer from the bottom lets its content scroll instead', async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer @defaultOpen={{true}} as |d|>
          <d.Content class="panel"><d.Title>Just opened</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    // no slide in
    await drawer.attributeOf('content', 'data-vaul-animate').should.equal('false')
    await drawer.drag(200, { duration: 200 })
    // too soon to drag
    await drawer.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('each direction drags toward its own edge', async function () {
    const DIRECTIONS = ['top', 'right', 'left'] as const
    await render(
      <template>
        <PanelStyles />
        {{#each DIRECTIONS as |direction|}}
          <Drawer @name={{direction}} @direction={{direction}} as |d|>
            <d.Trigger>{{direction}}</d.Trigger>
            <d.Content class="panel"><d.Title>{{direction}}</d.Title></d.Content>
          </Drawer>
        {{/each}}
      </template>,
    )
    for (const direction of DIRECTIONS) {
      const drawer = new DrawerHarness(direction)
      await drawer.open()
      await drawer.afterOpening()
      await drawer.read('direction').should.equal(direction)
      await drawer
        .styleOf('content', 'animation-name')
        .should.equal(`slideFrom${direction[0]!.toUpperCase()}${direction.slice(1)}`)
      await drawer.drag(40)
      // ${direction}: a short drag leaves it
      await drawer.read('isOpen').should.be.true()
      await drawer.drag(120)
      // ${direction}: a long one toward its edge closes it
      await drawer.read('isOpen').should.be.false()
    }
    await a11yAudit()
  })

  test('RTL: a left drawer is at the inline start, on the right, and drags right to close', async function () {
    await render(
      <template>
        <PanelStyles />
        <DirectionProvider @dir="rtl">
          <Drawer @direction="left" as |d|>
            <d.Trigger>فتح</d.Trigger>
            <d.Content class="panel"><d.Title>الدرج</d.Title></d.Content>
          </Drawer>
        </DirectionProvider>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    // it slides in from the right
    await drawer.styleOf('content', 'animation-name').should.equal('slideFromRight')
    await drawer.afterOpening()
    await drawer.read('side').should.equal('right')
    // against the right edge
    await the(Math.round(drawer.content!.getBoundingClientRect().right)).should.equal(
      window.innerWidth,
    )
    await drawer.drag(40)
    await drawer.read('isOpen').should.be.true()
    // it went right, not left
    await the(drawer.offset >= 0).should.be.true()
    await drawer.drag(120)
    // dragged right, it closes
    await drawer.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('snap points: it rests at the first, moves to others, and fades its overlay in at the last', async function () {
    const state = new State()
    const SNAP_POINTS = [0.25, '200px', 1]
    await render(
      <template>
        <PanelStyles />
        <Drawer
          @snapPoints={{SNAP_POINTS}}
          @activeSnapPoint={{state.snapPoint}}
          @onActiveSnapPointChange={{state.setSnapPoint}}
          as |d|
        >
          <d.Trigger>Open</d.Trigger>
          <d.Overlay class="shade" />
          <d.Content class="panel tall">
            <d.Handle />
            <d.Title>Snap</d.Title>
            <button type="button" data-test-middle {{on "click" (fn d.setActiveSnapPoint "200px")}}>
              200px
            </button>
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    const height = window.innerHeight
    await drawer.open()
    await drawer.attributeOf('content', 'data-vaul-snap-points').should.equal('true')
    await waitUntil(() => drawer.content!.getAttribute('data-vaul-delayed-snap-points') === 'true')
    await drawer.read('activeSnapPoint').should.equal('0.25')
    // its first snap point, a quarter of the screen up
    await the(drawer.content!.style.getPropertyValue('--snap-point-height')).should.equal(
      `${height - 0.25 * height}px`,
    )
    drawer.finishAnimations()
    await the(Math.round(drawer.offset)).should.equal(Math.round(height * 0.75))
    // no overlay below the last
    await drawer.attributeOf('overlay', 'data-vaul-snap-points-overlay').should.equal('false')

    await fixture('middle').locate().click()
    await the(state.snapPoint).should.equal('200px')
    await drawer.read('activeSnapPoint').should.equal('200px')
    drawer.finishAnimations()
    // 200px of it showing
    await the(Math.round(drawer.offset)).should.equal(height - 200)

    await drawer.tapHandle()
    // a tap on the handle goes to the next
    await drawer.read('activeSnapPoint').should.equal('1')
    drawer.finishAnimations()
    // all of it
    await drawer.read('offset').should.equal(0)
    await drawer.attributeOf('overlay', 'data-vaul-snap-points-overlay').should.equal('true')
    // the overlay, from the last on
    await drawer.styleOf('overlay', 'opacity').should.equal('1')

    state.snapPoint = 0.25
    await settled()
    drawer.finishAnimations()
    // @activeSnapPoint moves it
    await the(Math.round(drawer.offset)).should.equal(Math.round(height * 0.75))
    await a11yAudit()
  })

  test('snap points: a slow drag lets go at the nearest, and the handle closes it after the last', async function () {
    const SNAP_POINTS = [0.5, 1]
    await render(
      <template>
        <PanelStyles />
        <Drawer @snapPoints={{SNAP_POINTS}} @defaultActiveSnapPoint={{1}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay class="shade" />
          <d.Content class="panel tall">
            <d.Handle />
            <d.Title>Snap</d.Title>
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    const height = window.innerHeight
    await drawer.open()
    await drawer.afterOpening()
    await drawer.read('activeSnapPoint').should.equal('1')

    await drawer.drag(height * 0.4, { duration: 1500 })
    await drawer.read('isOpen').should.be.true()
    // nearer half way than all the way up
    await drawer.read('activeSnapPoint').should.equal('0.5')
    drawer.finishAnimations()
    await the(Math.round(drawer.offset)).should.equal(Math.round(height / 2))

    await drawer.tapHandle()
    await drawer.read('activeSnapPoint').should.equal('1')
    await drawer.tapHandle()
    // a tap at the last snap point closes it
    await drawer.read('isOpen').should.be.false()
    await waitUntil(() => drawer.content === null)
    await a11yAudit()
  })

  test('@closeThreshold: how much of it a slow drag must hide to close it', async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer @closeThreshold={{0.5}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content class="panel"><d.Title>Half</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.afterOpening()
    await drawer.drag(120, { duration: 900 })
    // 120px of 300px is under half
    await drawer.read('isOpen').should.be.true()
    await drawer.drag(170, { duration: 900 })
    // 170px is over half
    await drawer.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('@fadeFromIndex and @snapToSequentialPoint', async function () {
    const SNAP_POINTS = [0.25, 0.5, 1]
    await render(
      <template>
        <PanelStyles />
        <Drawer
          @name="fade"
          @snapPoints={{SNAP_POINTS}}
          @fadeFromIndex={{1}}
          @defaultActiveSnapPoint={{1}}
          as |d|
        >
          <d.Trigger>Fade</d.Trigger>
          <d.Overlay class="shade" />
          <d.Content class="panel tall">
            <d.Title>Fade</d.Title>
            <button type="button" data-test-quarter {{on "click" (fn d.setActiveSnapPoint 0.25)}}>
              A quarter
            </button>
            <button type="button" data-test-half {{on "click" (fn d.setActiveSnapPoint 0.5)}}>
              Half
            </button>
          </d.Content>
        </Drawer>
        <Drawer
          @name="sequential"
          @snapPoints={{SNAP_POINTS}}
          @snapToSequentialPoint={{true}}
          @defaultActiveSnapPoint={{1}}
          as |d|
        >
          <d.Trigger>Sequential</d.Trigger>
          <d.Content class="panel tall"><d.Title>Sequential</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const fade = new DrawerHarness('fade')
    await fade.open()
    await fixture('quarter').locate().click()
    await fade.attributeOf('overlay', 'data-vaul-snap-points-overlay').should.equal('false')
    await fixture('half').locate().click()
    // the overlay from the second on
    await fade.attributeOf('overlay', 'data-vaul-snap-points-overlay').should.equal('true')
    await fade.pressEscape()

    const sequential = new DrawerHarness('sequential')
    await sequential.open()
    await sequential.afterOpening()
    await sequential.swipe(300)
    // a fast swipe doesn't close it
    await sequential.read('isOpen').should.be.true()
    // it goes to the next snap point down
    await sequential.read('activeSnapPoint').should.equal('0.5')
    await a11yAudit()
  })

  test('the Handle: @preventCycle, and a long press, are not taps', async function () {
    const SNAP_POINTS = [0.5, 1]
    await render(
      <template>
        <PanelStyles />
        <Drawer @snapPoints={{SNAP_POINTS}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content class="panel tall">
            <d.Handle @preventCycle={{true}} />
            <d.Title>Handle</d.Title>
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.tapHandle()
    // @preventCycle: it stays
    await drawer.read('activeSnapPoint').should.equal('0.5')
    await a11yAudit()
  })

  test('@handleOnly: only the handle drags it', async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer @direction="right" @handleOnly={{true}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content class="panel">
            <d.Title>Handle only</d.Title>
            <d.Handle />
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.afterOpening()
    await drawer.drag(150)
    // a drag on the content does nothing
    await drawer.read('isOpen').should.be.true()
    await drawer.read('offset').should.equal(0)
    await drawer.drag(150, { from: drawer.handle! })
    // a drag on the handle closes it
    await drawer.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('data-vaul-no-drag, and content that has scrolled, stop a drag', async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content class="panel">
            <d.Title>Scrolling</d.Title>
            <div data-vaul-no-drag data-test-slider>A slider</div>
            <div class="scroller" data-test-scroller tabindex="0"><div>Long</div></div>
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.afterOpening()
    await drawer.drag(200, { from: fixture('slider').element })
    // not from data-vaul-no-drag
    await drawer.read('isOpen').should.be.true()

    const scroller = fixture('scroller').element
    scroller.scrollTop = 50
    await drawer.drag(200, { from: scroller })
    // not while its content is scrolled down
    await drawer.read('isOpen').should.be.true()
    scroller.scrollTop = 0
    await wait(120)
    await drawer.drag(200, { from: scroller })
    // scrolled back to the top, it drags
    await drawer.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('@shouldScaleBackground scales the wrapper back while it is open', async function () {
    await render(
      <template>
        <PanelStyles />
        <div data-vaul-drawer-wrapper data-test-wrapper>
          <Drawer @shouldScaleBackground={{true}} as |d|>
            <d.Trigger>Open</d.Trigger>
            <d.Overlay class="shade" />
            <d.Content class="panel"><d.Title>Scaled</d.Title></d.Content>
          </Drawer>
        </div>
      </template>,
    )
    const drawer = new DrawerHarness()
    const wrapper = fixture('wrapper').element
    const body = document.body.style.background
    await drawer.open()
    const scale = (window.innerWidth - 26) / window.innerWidth
    // scaled back by 26px
    await the(Math.abs(scaleOf(wrapper) - scale) < 1e-5).should.be.true()
    await the(wrapper.style.borderRadius).should.equal('8px')
    await the(wrapper.style.transformOrigin).should.equal('center top')
    // on black
    await the(document.body.style.backgroundColor).should.equal('black')

    await drawer.pressEscape()
    // back as it was
    await the(wrapper.style.transform).should.equal('')
    await the(wrapper.style.borderRadius).should.equal('')
    await wait(510)
    // and so is the body's background
    await the(document.body.style.background).should.equal(body)
    await a11yAudit()
  })

  test('@setBackgroundColorOnScale={{false}} leaves the body alone', async function () {
    await render(
      <template>
        <PanelStyles />
        <div data-vaul-drawer-wrapper data-test-wrapper>
          <Drawer @shouldScaleBackground={{true}} @setBackgroundColorOnScale={{false}} as |d|>
            <d.Trigger>Open</d.Trigger>
            <d.Content class="panel"><d.Title>Scaled</d.Title></d.Content>
          </Drawer>
        </div>
      </template>,
    )
    const drawer = new DrawerHarness()
    const background = document.body.style.backgroundColor
    await drawer.open()
    // scaled
    await the(scaleOf(fixture('wrapper').element) < 1).should.be.true()
    // but not on black
    await the(document.body.style.backgroundColor).should.equal(background)
    await drawer.pressEscape()
    await a11yAudit()
  })

  test('a nested drawer steps its parent back while it is open', async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer @name="outer" as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay class="shade" />
          <d.Content class="panel">
            <d.Title>Outer</d.Title>
            <d.Nested @name="inner" as |n|>
              <n.Trigger>More</n.Trigger>
              <n.Overlay class="shade" />
              <n.Content class="panel"><n.Title>Inner</n.Title></n.Content>
            </d.Nested>
          </d.Content>
        </Drawer>
      </template>,
    )
    const outer = new DrawerHarness('outer')
    const inner = new DrawerHarness('inner')
    await outer.open()
    await outer.afterOpening()
    await inner.open()
    const scale = (window.innerWidth - 16) / window.innerWidth
    // the outer one is scaled back
    await the(Math.abs(scaleOf(outer.content!) - scale) < 1e-5).should.be.true()
    // and up
    await the(
      outer.content!.style.transform.endsWith('translate3d(0px, -16px, 0px)'),
    ).should.be.true()
    await inner.read('isOpen').should.be.true()
    await pressEscape()
    // Escape closes the inner one
    await inner.read('isOpen').should.be.false()
    // and leaves the outer one
    await outer.read('isOpen').should.be.true()
    outer.finishAnimations()
    const matrix = new DOMMatrixReadOnly(getComputedStyle(outer.content!).transform)
    // which comes forward again, at full size
    await the(matrix.a).should.equal(1)
    // As vaul's does, 500ms after the nested drawer closes the parent reads its translate and
    // pins it (with no transition). Its 0.5s transition started a frame or so after that timer
    // did, so when the timer fires first it reads the transition's last hundredths of a pixel
    // (-0.0001px in CI), and finishAnimations() has nothing left to finish.
    // and back in place (${outer.offset}px)
    await the(Math.abs(outer.offset) < 0.1).should.be.true()
    await a11yAudit()
  })

  test('@modal={{false}}: no overlay, and a press outside leaves it open', async function () {
    await render(
      <template>
        <PanelStyles />
        <button type="button" data-test-outside>Outside</button>
        <Drawer @modal={{false}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Overlay class="shade" />
          <d.Content class="panel"><d.Title>Non-modal</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.read('isModal').should.be.false()
    await drawer.read('overlay').should.be.null()
    await pressOutside(fixture('outside').element)
    // still open
    await drawer.read('isOpen').should.be.true()
    // the page is usable
    await fixture('outside').attributeOf('element', 'inert').should.be.null()
    await drawer.pressEscape()
    // Escape still closes it
    await drawer.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test("ember-primitives' Drawer: onClose hears a form's returnValue, and onAnimationEnd the end", async function () {
    const closed: string[] = []
    const ended: boolean[] = []
    const onClose = (value: string) => closed.push(value)
    const onAnimationEnd = (open: boolean) => ended.push(open)
    await render(
      <template>
        <PanelStyles />
        <Drawer @onClose={{onClose}} @onAnimationEnd={{onAnimationEnd}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content class="panel">
            <d.Title>Confirm</d.Title>
            <form method="dialog">
              <button type="submit" value="confirmed" data-test-confirm>Confirm</button>
            </form>
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await waitUntil(() => ended.length === 1, { timeout: 2000 })
    // opened
    await the(ended).should.eql([true])
    await fixture('confirm').locate().click()
    await drawer.read('isOpen').should.be.false()
    await the(closed).should.eql(['confirmed'])
    await waitUntil(() => ended.length === 2, { timeout: 2000 })
    // closed
    await the(ended).should.eql([true, false])
    await a11yAudit()
  })

  test('with an input focused, a smaller visual viewport resizes it to stay in view', async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer @defaultOpen={{true}} as |d|>
          <d.Content class="panel">
            <d.Title>Keyboard</d.Title>
            <input aria-label="Name" data-test-name />
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    const viewport = window.visualViewport
    if (!viewport) {
      // no visual viewport in this browser
      await the(true).should.be.true()
      return
    }
    await fixture('name').locate().focus()
    viewport.dispatchEvent(new Event('resize'))
    // its height is kept
    await the(drawer.content!.style.height).should.equal('300px')
    // above the (absent) keyboard
    await the(drawer.content!.style.bottom).should.equal('0px')
    await rerender()
    await a11yAudit()
  })

  test('@repositionInputs={{false}} leaves it to the browser', async function () {
    await render(
      <template>
        <PanelStyles />
        <Drawer @defaultOpen={{true}} @repositionInputs={{false}} as |d|>
          <d.Content class="panel">
            <d.Title>Keyboard</d.Title>
            <input aria-label="Name" data-test-name />
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await fixture('name').locate().focus()
    window.visualViewport?.dispatchEvent(new Event('resize'))
    // its height is its own
    await the(drawer.content!.style.height).should.equal('')
    await the(drawer.content!.style.bottom).should.equal('')
    await a11yAudit()
  })

  test('a close that @open refuses leaves its snap point where it is', async function () {
    const SNAP_POINTS = [0.5, 1]
    const refuse = () => {}
    await render(
      <template>
        <PanelStyles />
        <Drawer
          @open={{true}}
          @onOpenChange={{refuse}}
          @snapPoints={{SNAP_POINTS}}
          @defaultActiveSnapPoint={{1}}
          as |d|
        >
          <d.Content class="panel tall"><d.Title>Refused</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.pressEscape()
    await wait(600)
    await settled()
    // still open
    await drawer.read('isOpen').should.be.true()
    // and still at its last snap point
    await drawer.read('activeSnapPoint').should.equal('1')
  })

  test('closed by @open, as vaul keeps it, its snap point stays', async function () {
    const state = new State()
    state.open = true
    const SNAP_POINTS = [0.25, 1]
    await render(
      <template>
        <PanelStyles />
        <Drawer
          @open={{state.open}}
          @snapPoints={{SNAP_POINTS}}
          @defaultActiveSnapPoint={{1}}
          @onActiveSnapPointChange={{state.setSnapPoint}}
          as |d|
        >
          <d.Content class="panel tall"><d.Title>Parent</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    state.open = false
    await settled()
    await wait(600)
    // no snap point change
    await the(state.changes).should.eql([])
  })

  test('destroyed while open, a scaled background puts the body back', async function () {
    class Show {
      @tracked value = true
    }
    const show = new Show()
    const body = document.body.style.background
    await render(
      <template>
        <PanelStyles />
        <div data-vaul-drawer-wrapper>
          {{#if show.value}}
            <Drawer @defaultOpen={{true}} @shouldScaleBackground={{true}} as |d|>
              <d.Content class="panel"><d.Title>Gone</d.Title></d.Content>
            </Drawer>
          {{/if}}
        </div>
      </template>,
    )
    // on black
    await the(document.body.style.backgroundColor).should.equal('black')
    show.value = false
    await settled()
    await wait(600)
    // not black
    await the(document.body.style.backgroundColor).should.not.equal('black')
    await the(document.body.style.background).should.equal(body)
  })

  test('closed before it has finished opening, onAnimationEnd hears only the close', async function () {
    const state = new State()
    const ended: boolean[] = []
    const onAnimationEnd = (open: boolean) => ended.push(open)
    await render(
      <template>
        <PanelStyles />
        <Drawer @open={{state.open}} @onAnimationEnd={{onAnimationEnd}} as |d|>
          <d.Content class="panel"><d.Title>Quick</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    // Not through helpers that wait for settled(), which waits for the opening too.
    state.open = true
    await wait(100)
    state.open = false
    await wait(600)
    await settled()
    await the(ended).should.eql([false])
  })

  test('two quick taps on the handle move it two snap points, as vaul does', async function () {
    const SNAP_POINTS = [0.25, 0.5, 1]
    await render(
      <template>
        <PanelStyles />
        <Drawer @defaultOpen={{true}} @snapPoints={{SNAP_POINTS}} as |d|>
          <d.Content class="panel tall"><d.Handle /><d.Title>Twice</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    // Native clicks, both inside the 120ms wait: the helper's would wait out the first.
    drawer.handle!.click()
    drawer.handle!.click()
    await settled()
    // each tap moves it one
    await drawer.read('activeSnapPoint').should.equal('1')
  })

  test('a tap on the handle does nothing once the drawer is gone', async function () {
    const state = new State()
    state.open = true
    class Show {
      @tracked value = true
    }
    const show = new Show()
    const SNAP_POINTS = [0.5, 1]
    await render(
      <template>
        <PanelStyles />
        {{#if show.value}}
          <Drawer
            @open={{state.open}}
            @snapPoints={{SNAP_POINTS}}
            @onActiveSnapPointChange={{state.setSnapPoint}}
            as |d|
          >
            <d.Content class="panel tall"><d.Handle /><d.Title>Gone</d.Title></d.Content>
          </Drawer>
        {{/if}}
      </template>,
    )
    // A native click: the helper's would wait out the tap.
    new DrawerHarness().handle!.click()
    show.value = false
    await wait(300)
    await settled()
    // no snap point change after it was destroyed
    await the(state.changes).should.eql([])
  })

  test('settled() waits for its timers: the animation end, the body and a nested parent', async function () {
    const ended: boolean[] = []
    const onAnimationEnd = (open: boolean) => ended.push(open)
    await render(
      <template>
        <PanelStyles />
        <div data-vaul-drawer-wrapper>
          <Drawer
            @name="outer"
            @shouldScaleBackground={{true}}
            @onAnimationEnd={{onAnimationEnd}}
            as |d|
          >
            <d.Trigger>Open</d.Trigger>
            <d.Content class="panel">
              <d.Title>Outer</d.Title>
              <d.Nested @name="inner" as |n|>
                <n.Trigger>More</n.Trigger>
                <n.Content class="panel"><n.Title>Inner</n.Title></n.Content>
              </d.Nested>
            </d.Content>
          </Drawer>
        </div>
      </template>,
    )
    const outer = new DrawerHarness('outer')
    const inner = new DrawerHarness('inner')
    const body = document.body.style.background
    await outer.open()
    // opened
    await the(ended).should.eql([true])
    await inner.open()
    await inner.pressEscape()
    // the parent is pinned in place
    await the(outer.content!.style.transition).should.equal('none')
    await outer.pressEscape()
    // closed
    await the(ended).should.eql([true, false])
    // the body's background is back
    await the(document.body.style.background).should.equal(body)
  })
})

import { module, test } from 'qunit'
import { setupTest } from 'test-app/tests/helpers'
import { settled } from '@ember/test-helpers'
import { destroy } from '@ember/destroyable'
import {
  devicePosture,
  postureOf,
  RAIL_CENTRE_LINE,
  type DevicePostureInput,
  type PostureView,
} from '@ember-joinery/primitives/device-posture'
import {
  POSTURE_INPUTS as P,
  setDefaultDevicePosture,
  setupDevicePosture,
} from '@ember-joinery/test-support'

/** A window that a test changes by hand, with a clock that the test moves. */
class FakeView implements PostureView {
  innerWidth = 0
  innerHeight = 0
  outerWidth = 0
  outerHeight = 0
  installed = false
  finePointer = false
  navigator = {}
  ticks: (() => void)[] = []
  listeners = new Set<() => void>()
  turns = new Set<() => void>()
  /** The listeners of the document and of the visual viewport. */
  shown = new Set<() => void>()
  zooms = new Set<() => void>()
  document = {
    visibilityState: 'visible',
    addEventListener: (_type: string, listener: () => void) => this.shown.add(listener),
    removeEventListener: (_type: string, listener: () => void) => this.shown.delete(listener),
  }
  visualViewport = {
    addEventListener: (_type: string, listener: () => void) => this.zooms.add(listener),
    removeEventListener: (_type: string, listener: () => void) => this.zooms.delete(listener),
  }
  /** The time between two looks, as the reader asked for it. */
  interval = 0
  screen = {
    width: 466,
    height: 678,
    orientation: {
      angle: 0,
      addEventListener: (_type: string, listener: () => void) => this.turns.add(listener),
      removeEventListener: (_type: string, listener: () => void) => this.turns.delete(listener),
    },
  }

  constructor(input: DevicePostureInput) {
    this.put(input)
  }

  put(input: DevicePostureInput) {
    this.innerWidth = input.innerWidth
    this.innerHeight = input.innerHeight
    this.outerWidth = input.outerWidth
    this.outerHeight = input.outerHeight
    this.installed = input.installed
    this.finePointer = input.finePointer
    this.screen.width = input.screenWidth
    this.screen.height = input.screenHeight
    this.screen.orientation.angle = input.angle
  }

  matchMedia(query: string) {
    return { matches: query.includes('standalone') ? this.installed : this.finePointer }
  }

  /** Each type of event that the reader listens for on the window. */
  types = new Set<string>()

  addEventListener(type: string, listener: () => void) {
    this.types.add(type)
    this.listeners.add(listener)
  }

  removeEventListener(_type: string, listener: () => void) {
    this.listeners.delete(listener)
  }

  setInterval(tick: () => void, interval: number) {
    this.interval = interval
    this.ticks.push(tick)
    return this.ticks.length
  }

  clearInterval(id: number) {
    this.ticks[id - 1] = () => {}
    this.cleared = true
  }

  cleared = false

  resize() {
    for (const listener of this.listeners) listener()
  }

  tick() {
    for (const tick of this.ticks) tick()
  }
}

module('Integration | primitives | device-posture', function (hooks) {
  setupTest(hooks)
  // These tests give the reader a window of their own, so they have no default posture.
  hooks.beforeEach(() => setDefaultDevicePosture(undefined))
  hooks.afterEach(() => setDefaultDevicePosture(P.desktop))

  test('closed in portrait: the strip is at the right', function (assert) {
    assert.deepEqual(postureOf(P.closedPortrait), {
      host: 'installed',
      posture: 'closedPortrait',
      strip: 84,
      stripSide: 'right',
      pageWidth: 382,
      height: 678,
      settled: true,
      chrome: 'rail',
      railTop: 174,
      railBottom: 25,
    })
    assert.strictEqual(RAIL_CENTRE_LINE, 36, "the rail's axis, from the page edge")
  })

  test('closed in landscape: the strip is at the right, or at the left at 90°', function (assert) {
    const right = postureOf(P.closedLandscapeRight)
    assert.strictEqual(right.posture, 'closedLandscape')
    assert.strictEqual(right.strip, 84)
    assert.strictEqual(right.stripSide, 'right')
    assert.strictEqual(right.pageWidth, 594)
    assert.strictEqual(right.height, 466)
    assert.strictEqual(right.chrome, 'rail')
    assert.strictEqual(right.railTop, 82)
    assert.true(right.settled)

    const left = postureOf(P.closedLandscapeLeft)
    assert.strictEqual(left.stripSide, 'left')
    assert.strictEqual(left.strip, 84)
    assert.strictEqual(
      postureOf({ ...P.closedPortrait, angle: 90 }).stripSide,
      'right',
      'only closed in landscape has the strip at the left',
    )
  })

  test('open in landscape: a strip; open in portrait: none', function (assert) {
    const wide = postureOf(P.openLandscape)
    assert.strictEqual(wide.posture, 'openLandscape')
    assert.strictEqual(wide.strip, 84)
    assert.strictEqual(wide.stripSide, 'right')
    assert.strictEqual(wide.pageWidth, 867)
    assert.strictEqual(wide.chrome, 'rail')
    assert.strictEqual(wide.railTop, 124)
    assert.true(wide.settled)

    assert.deepEqual(postureOf(P.openPortrait), {
      host: 'installed',
      posture: 'openPortrait',
      strip: 0,
      stripSide: 'none',
      pageWidth: 669,
      height: 951,
      settled: true,
      chrome: 'floating',
      railTop: 124,
      railBottom: 25,
    })
  })

  test('at launch the page has the size of the screen: the outer size decides', function (assert) {
    const closed = postureOf(P.closedPortraitLaunch)
    assert.strictEqual(closed.posture, 'closedPortrait')
    assert.strictEqual(closed.strip, 84)
    assert.strictEqual(closed.pageWidth, 382)
    assert.strictEqual(closed.chrome, 'rail')
    assert.false(closed.settled)

    const turned = postureOf(P.closedLandscapeLeftLaunch)
    assert.strictEqual(turned.posture, 'closedLandscape')
    assert.strictEqual(turned.strip, 84)
    assert.strictEqual(turned.stripSide, 'left')
    assert.strictEqual(turned.pageWidth, 594)
    assert.strictEqual(turned.height, 466)
    assert.false(turned.settled)

    const wide = postureOf(P.openLandscapeLaunch)
    assert.strictEqual(wide.posture, 'openLandscape')
    assert.strictEqual(wide.strip, 84)
    assert.strictEqual(wide.pageWidth, 867)
    assert.false(wide.settled)

    const tall = postureOf(P.openPortraitLaunch)
    assert.strictEqual(tall.posture, 'openPortrait')
    assert.strictEqual(tall.strip, 0, 'open in portrait has no strip')
    assert.strictEqual(tall.stripSide, 'none')
    assert.strictEqual(tall.chrome, 'floating')
    assert.strictEqual(tall.height, 951)
    assert.false(tall.settled, "the page's size is not true yet")
  })

  test('Safari on the closed Duo: the strip is not the page’s', function (assert) {
    const safari = postureOf(P.safariClosed)
    assert.strictEqual(safari.host, 'browser')
    assert.strictEqual(safari.posture, 'phone')
    assert.strictEqual(safari.strip, 0)
    assert.strictEqual(safari.stripSide, 'none')
    assert.strictEqual(safari.pageWidth, 382)
    assert.strictEqual(safari.height, 580)
    assert.strictEqual(safari.chrome, 'floating')
    assert.true(safari.settled)
    assert.strictEqual(
      postureOf({ ...P.closedPortraitLaunch, installed: false }).strip,
      0,
      'the launch rule is for the installed app only',
    )
  })

  test('a desktop gets a bar, another phone gets floating controls', function (assert) {
    const desktop = postureOf(P.desktop)
    assert.strictEqual(desktop.posture, 'desktop')
    assert.strictEqual(desktop.chrome, 'bar')
    assert.strictEqual(desktop.strip, 0)
    assert.strictEqual(desktop.pageWidth, 1440)
    assert.strictEqual(desktop.height, 800)

    for (const installed of [true, false]) {
      const phone = postureOf({ ...P.phone, installed })
      assert.strictEqual(phone.posture, 'phone')
      assert.strictEqual(phone.strip, 0, 'the launch rule is for the sizes of the Duo only')
      assert.strictEqual(phone.chrome, 'floating')
      assert.true(phone.settled)
    }
  })

  test('the reader reads the window, and follows a resize and a turn', async function (assert) {
    const view = new FakeView(P.closedPortraitLaunch)
    const owner = {}
    const reader = devicePosture(owner, view)
    assert.false(reader.current.settled, 'at launch')
    assert.strictEqual(reader.current.strip, 84)

    view.put(P.closedPortrait)
    view.resize()
    assert.true(reader.current.settled, 'a resize')

    view.put(P.closedLandscapeLeft)
    for (const turn of view.turns) turn()
    assert.strictEqual(reader.current.stripSide, 'left', 'a turn')

    destroy(owner)
    await settled()
    assert.strictEqual(view.listeners.size, 0, 'it stops listening')
    assert.strictEqual(view.turns.size, 0)
    assert.true(view.cleared, 'and looking')
  })

  test('the reader looks for itself each 400 ms, and does not stop', function (assert) {
    const view = new FakeView(P.openLandscapeLaunch)
    const reader = devicePosture({}, view)
    assert.strictEqual(view.ticks.length, 1)
    assert.strictEqual(view.interval, 400)

    // iOS takes the strip away and sends no resize.
    view.put(P.openPortrait)
    assert.strictEqual(reader.current.strip, 84, 'not seen yet')
    view.tick()
    assert.strictEqual(reader.current.posture, 'openPortrait', 'seen on the next look')

    // More than 20 s later, the phone turns and iOS sends no event.
    for (let look = 2; look <= 200; look++) view.tick()
    assert.false(view.cleared, 'it did not stop')
    const same = reader.current
    view.tick()
    assert.strictEqual(reader.current, same, 'a look that finds no change makes no new object')
    view.put(P.openLandscape)
    view.tick()
    assert.strictEqual(reader.current.chrome, 'rail', 'the rail shows when the strip comes back')
  })

  test('the reader ignores a reading while the document is hidden', function (assert) {
    const view = new FakeView(P.closedPortrait)
    const reader = devicePosture({}, view)
    // The app switcher gives the page the whole width for a moment.
    view.document.visibilityState = 'hidden'
    view.put({ ...P.closedPortrait, innerWidth: 466 })
    view.tick()
    view.resize()
    assert.strictEqual(reader.current.pageWidth, 382, 'the false size is not read')

    view.put(P.closedLandscapeRight)
    view.document.visibilityState = 'visible'
    for (const shown of view.shown) shown()
    assert.strictEqual(reader.current.posture, 'closedLandscape', 'it reads when the page shows')
  })

  test('the reader reads on a turn of the window and on a change of the visual viewport', async function (assert) {
    const view = new FakeView(P.closedPortrait)
    const owner = {}
    const reader = devicePosture(owner, view)
    assert.deepEqual([...view.types].sort(), ['orientationchange', 'resize'])

    view.put(P.closedLandscapeRight)
    for (const zoom of view.zooms) zoom()
    assert.strictEqual(reader.current.posture, 'closedLandscape', 'the visual viewport')

    destroy(owner)
    await settled()
    assert.strictEqual(view.listeners.size + view.shown.size + view.zooms.size, 0)
  })

  test('there is a posture where there is no window', function (assert) {
    assert.strictEqual(devicePosture({}, null).current.chrome, 'floating')
  })

  module('setupDevicePosture', function (hooks) {
    const emulation = setupDevicePosture(hooks, P.closedPortrait)

    test('it puts each reader in the posture, and changes it', function (assert) {
      const reader = devicePosture(this.owner)
      assert.strictEqual(reader.current.posture, 'closedPortrait')
      assert.strictEqual(reader.current.chrome, 'rail')

      emulation.set(P.desktop)
      assert.strictEqual(reader.current.chrome, 'bar')

      emulation.set(undefined)
      assert.strictEqual(reader.current.strip, 0, 'the test browser itself')
    })

    test('a default posture is the posture of a test that sets none', function (assert) {
      const reader = devicePosture(this.owner)
      setDefaultDevicePosture(P.phone)
      emulation.set(undefined)
      assert.strictEqual(reader.current.posture, 'phone')
      assert.strictEqual(reader.current.chrome, 'floating')
      setDefaultDevicePosture(P.desktop)
      assert.strictEqual(reader.current.posture, 'desktop')
    })
  })
})

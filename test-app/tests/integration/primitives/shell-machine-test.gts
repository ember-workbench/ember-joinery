import { module, test } from 'qunit'
import { setupTest } from 'test-app/tests/helpers'
import { postureOf } from '@ember-joinery/primitives/device-posture'
import { POSTURE_INPUTS as P } from '@ember-joinery/test-support'
import {
  ISLAND_ROOM,
  ShellCaptureState,
  ShellContentState,
  ShellOverlayState,
  ShellSplashState,
  shellMachine,
  type ShellMachine,
} from '@ember-joinery/primitives/shell'

const CLOSED = postureOf(P.closedPortrait)
const OPEN_WIDE = postureOf(P.openLandscape)
const OPEN_TALL = postureOf(P.openPortrait)

/** Each emit of the machine, as one line. */
function record(machine: ShellMachine): string[] {
  const log: string[] = []
  machine.on(machine.surfaceOpened, e =>
    log.push(`opened ${String(e['surface'])}${e['groupId'] ? ` ${String(e['groupId'])}` : ''}`),
  )
  machine.on(machine.surfaceClosed, e => log.push(`closed ${String(e['surface'])}`))
  machine.on(machine.itemPicked, e =>
    log.push(`picked ${String(e['itemId'])} in ${String(e['surface'])}`),
  )
  machine.on(machine.islandRoomChanged, e =>
    log.push(`room ${String(e['was'])} to ${String(e['room'])}`),
  )
  machine.on(machine.railSetChanged, e =>
    log.push(`rail ${String(e['was'])} to ${String(e['railSet'])}`),
  )
  return log
}

module('Integration | primitives | shell machine', function (hooks) {
  setupTest(hooks)

  test('it starts on the page, with the splash, the main set and floating controls', function (assert) {
    const machine = shellMachine(this.owner)
    assert.strictEqual(machine.content, ShellContentState.Page)
    assert.strictEqual(machine.overlay, ShellOverlayState.None)
    assert.strictEqual(machine.splash, ShellSplashState.Showing)
    assert.strictEqual(machine.railSet, 'main')
    assert.strictEqual(machine.chrome, 'floating', 'before the first measure')
    assert.deepEqual(machine.under, [])
  })

  test('ready sends the splash away', function (assert) {
    const machine = shellMachine(this.owner)
    machine.ready()
    assert.strictEqual(machine.splash, ShellSplashState.Gone)
    assert.strictEqual(machine.content, ShellContentState.Page, 'the other regions stay')
  })

  test('measured gives the chrome', function (assert) {
    const machine = shellMachine(this.owner)
    machine.measured(CLOSED)
    assert.strictEqual(machine.chrome, 'rail')
    assert.strictEqual(machine.posture, CLOSED)
    machine.measured(OPEN_TALL)
    assert.strictEqual(machine.chrome, 'floating')
  })

  test('each surface opens from the page and closes back to it', function (assert) {
    const machine = shellMachine(this.owner)
    machine.measured(CLOSED)
    const log = record(machine)

    machine.openMenu()
    assert.strictEqual(machine.content, ShellContentState.Menu)
    assert.strictEqual(machine.railSet, 'menu')
    machine.close()
    assert.strictEqual(machine.content, ShellContentState.Page)
    assert.strictEqual(machine.railSet, 'main')

    machine.openSheet()
    assert.strictEqual(machine.content, ShellContentState.Sheet)
    assert.strictEqual(machine.railSet, 'main', 'the rail stays and still works')
    machine.close()
    assert.strictEqual(machine.content, ShellContentState.Page)

    machine.openTakeOver()
    assert.strictEqual(machine.content, ShellContentState.TakeOver)
    assert.strictEqual(machine.railSet, 'none')
    machine.close()
    assert.strictEqual(machine.content, ShellContentState.Page)
    assert.strictEqual(machine.railSet, 'main')

    machine.openModal()
    assert.strictEqual(machine.content, ShellContentState.Modal)
    assert.strictEqual(machine.railSet, 'modal')
    machine.close()
    assert.strictEqual(machine.content, ShellContentState.Page)

    assert.deepEqual(log, [
      'opened menu',
      'rail main to menu',
      'closed menu',
      'rail menu to main',
      'opened sheet',
      'closed sheet',
      'opened takeOver',
      'rail main to none',
      'closed takeOver',
      'rail none to main',
      'opened modal',
      'rail main to modal',
      'closed modal',
      'rail modal to main',
    ])
  })

  test('the stack: menu, modal, context menu, and three closes', function (assert) {
    const machine = shellMachine(this.owner)
    machine.measured(CLOSED)
    const log = record(machine)

    machine.openMenu()
    machine.openModal()
    assert.strictEqual(machine.content, ShellContentState.Modal)
    assert.deepEqual(machine.under, ['menu'])
    assert.strictEqual(machine.railSet, 'modal')

    machine.openContextMenu('more')
    assert.strictEqual(machine.overlay, ShellOverlayState.ContextMenu)
    assert.strictEqual(machine.contextGroup, 'more')
    assert.strictEqual(machine.content, ShellContentState.Modal, 'the modal stays under it')
    assert.strictEqual(machine.railSet, 'modal', 'a context menu has no set')

    machine.openSheet()
    assert.strictEqual(
      machine.content,
      ShellContentState.Modal,
      'nothing opens under a context menu',
    )

    machine.close()
    assert.strictEqual(machine.overlay, ShellOverlayState.None, 'the context menu goes first')
    assert.strictEqual(machine.contextGroup, undefined)
    assert.strictEqual(machine.content, ShellContentState.Modal)
    assert.strictEqual(machine.railSet, 'modal')

    machine.close()
    assert.strictEqual(machine.content, ShellContentState.Menu)
    assert.deepEqual(machine.under, [])
    assert.strictEqual(machine.railSet, 'menu')

    machine.close()
    assert.strictEqual(machine.content, ShellContentState.Page)
    assert.strictEqual(machine.railSet, 'main')

    machine.close()
    assert.strictEqual(machine.content, ShellContentState.Page, 'a close on the page does nothing')

    assert.deepEqual(log, [
      'opened menu',
      'rail main to menu',
      'opened modal',
      'rail menu to modal',
      'opened contextMenu more',
      'closed contextMenu',
      'closed modal',
      'rail modal to menu',
      'closed menu',
      'rail menu to main',
    ])
  })

  test('a sheet on a menu keeps the set of the menu', function (assert) {
    const machine = shellMachine(this.owner)
    machine.measured(CLOSED)
    machine.openMenu()
    machine.openSheet()
    assert.strictEqual(machine.railSet, 'menu')
    machine.close()
    assert.strictEqual(machine.content, ShellContentState.Menu)
  })

  test('a menu in an open posture does not change the set', function (assert) {
    const machine = shellMachine(this.owner)
    for (const posture of [OPEN_WIDE, OPEN_TALL]) {
      machine.measured(posture)
      machine.openMenu()
      assert.strictEqual(machine.content, ShellContentState.Menu)
      assert.strictEqual(machine.railSet, 'main', posture.posture)
      machine.close()
    }
  })

  test('measured changes the set when the posture changes under an open menu', function (assert) {
    const machine = shellMachine(this.owner)
    machine.measured(OPEN_WIDE)
    machine.ready()
    machine.openMenu()
    const log = record(machine)

    machine.measured(CLOSED)
    assert.strictEqual(machine.railSet, 'menu')
    assert.strictEqual(machine.content, ShellContentState.Menu, 'the menu stays open')
    assert.strictEqual(machine.splash, ShellSplashState.Gone, 'and the splash stays away')
    machine.measured(CLOSED)
    machine.measured(OPEN_WIDE)
    assert.strictEqual(machine.railSet, 'main')
    assert.deepEqual(log, ['rail main to menu', 'rail menu to main'])
  })

  test('pick closes the context menu, or the menu', function (assert) {
    const machine = shellMachine(this.owner)
    machine.measured(CLOSED)
    machine.openMenu()
    machine.openContextMenu('post')
    const log = record(machine)

    machine.pick('rename')
    assert.strictEqual(machine.overlay, ShellOverlayState.None)
    assert.strictEqual(machine.content, ShellContentState.Menu, 'one level only')

    machine.pick('posts')
    assert.strictEqual(machine.content, ShellContentState.Page)

    machine.openModal()
    machine.pick('nothing')
    assert.strictEqual(machine.content, ShellContentState.Modal, 'a modal has no rows to pick')

    assert.deepEqual(log, [
      'picked rename in contextMenu',
      'closed contextMenu',
      'picked posts in menu',
      'closed menu',
      'rail menu to main',
      'opened modal',
      'rail main to modal',
    ])
  })

  test('capture starts and stops, and a second start only changes the kind', function (assert) {
    const machine = shellMachine(this.owner)
    assert.strictEqual(machine.capture, ShellCaptureState.Idle)
    assert.strictEqual(machine.captureKind, undefined)

    machine.captureStarted('camera')
    assert.strictEqual(machine.capture, ShellCaptureState.Capturing)
    assert.strictEqual(machine.captureKind, 'camera')
    machine.captureStarted('microphone')
    assert.strictEqual(machine.capture, ShellCaptureState.Capturing)
    assert.strictEqual(machine.captureKind, 'microphone')

    machine.captureStopped()
    assert.strictEqual(machine.capture, ShellCaptureState.Idle)
    assert.strictEqual(machine.captureKind, undefined)
    machine.captureStopped()
    assert.strictEqual(machine.capture, ShellCaptureState.Idle, 'a stop while idle does nothing')
  })

  test('the installed app leaves room for the island while it captures', function (assert) {
    assert.strictEqual(ISLAND_ROOM, 52)
    const machine = shellMachine(this.owner)
    assert.strictEqual(machine.islandRoom, 0)
    assert.strictEqual(machine.railTop, 0, 'before the first measure')
    machine.captureStarted('screen')
    assert.strictEqual(machine.islandRoom, 0, 'not measured yet: no host')
    assert.strictEqual(machine.railTop, 0)

    const tops = {
      closedPortrait: 174,
      closedLandscapeRight: 82,
      closedLandscapeLeft: 82,
      openLandscape: 124,
      openPortrait: 124,
    }
    for (const [name, top] of Object.entries(tops)) {
      machine.measured(postureOf(P[name as keyof typeof tops]))
      assert.strictEqual(machine.islandRoom, 52, name)
      assert.strictEqual(machine.railTop, top + 52, name)
    }
    machine.measured(postureOf({ ...P.phone, installed: true }))
    assert.strictEqual(machine.islandRoom, 52, 'another installed phone')

    for (const name of ['safariClosed', 'phone', 'desktop'] as const) {
      machine.measured(postureOf(P[name]))
      assert.strictEqual(machine.islandRoom, 0, `${name}: a browser`)
    }

    machine.measured(OPEN_WIDE)
    machine.captureStopped()
    assert.strictEqual(machine.islandRoom, 0)
    assert.strictEqual(machine.railTop, 124)
  })

  test('islandRoomChanged tells of each change, and only of a change', function (assert) {
    const machine = shellMachine(this.owner)
    machine.measured(OPEN_WIDE)
    const log = record(machine)

    machine.captureStarted('camera')
    machine.captureStarted('microphone')
    machine.measured(CLOSED)
    machine.measured(postureOf(P.safariClosed))
    machine.measured(OPEN_TALL)
    machine.captureStopped()
    machine.captureStopped()
    assert.deepEqual(log, ['room 0 to 52', 'room 52 to 0', 'room 0 to 52', 'room 52 to 0'])
  })

  test('capture events leave the other regions as they are', function (assert) {
    const machine = shellMachine(this.owner)
    machine.measured(CLOSED)
    machine.ready()
    machine.openMenu()
    machine.openContextMenu('more')

    const same = (when: string) => {
      assert.strictEqual(machine.content, ShellContentState.Menu, when)
      assert.strictEqual(machine.overlay, ShellOverlayState.ContextMenu, when)
      assert.strictEqual(machine.splash, ShellSplashState.Gone, when)
      assert.strictEqual(machine.railSet, 'menu', when)
    }
    machine.captureStarted('camera')
    same('a start')
    machine.captureStarted('screen')
    same('a second start')
    machine.captureStopped()
    same('a stop')
    machine.captureStopped()
    same('a stop while idle')
    machine.measured(OPEN_WIDE)
    assert.strictEqual(machine.capture, ShellCaptureState.Idle, 'and a measure leaves capture')
  })
})

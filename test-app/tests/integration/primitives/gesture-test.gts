import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import type { GestureMachine } from '@ember-joinery/primitives/gesture'
import {
  cameraPosition,
  clamp2D,
  clamp3D,
  dolly3D,
  fit2D,
  gesture,
  GestureState,
  gestureMachine,
  normalizeAngle,
  orbit3D,
  pan2D,
  pan3D,
  zoom2D,
  DEFAULT_CAMERA_3D,
  type DragInput,
} from '@ember-joinery/primitives/gesture'

const near = (a: number[], b: number[]) => a.every((n, i) => Math.abs(n - b[i]!) < 1e-6)

function pointer(target: Element, type: string, x: number, y: number, id = 1, button = 0) {
  target.dispatchEvent(
    new PointerEvent(type, {
      bubbles: true,
      pointerId: id,
      pointerType: id === 1 ? 'mouse' : 'touch',
      button,
      buttons: type === 'pointerup' ? 0 : 1,
      clientX: x,
      clientY: y,
    }),
  )
}

module('Integration | primitives | gesture', function (hooks) {
  setupRenderingTest(hooks)

  test('2D math: pan, zoom around a point, fit, clamp', function (assert) {
    assert.deepEqual(pan2D({ x: 1, y: 2, zoom: 1 }, 10, -5), { x: 11, y: -3, zoom: 1 })
    const zoomed = zoom2D({ x: 0, y: 0, zoom: 1 }, 2, 100, 50)
    assert.deepEqual(zoomed, { x: -100, y: -50, zoom: 2 }, 'the point under (100, 50) stays put')
    assert.strictEqual(zoom2D({ x: 0, y: 0, zoom: 8 }, 2, 0, 0).zoom, 8, 'it stops at maxZoom')
    assert.deepEqual(fit2D(800, 600, 400, 400), { x: 0, y: 50, zoom: 0.5 }, 'fits and centres')
    assert.strictEqual(clamp2D({ x: 0, y: 0, zoom: 0.01 }).zoom, 0.25)
  })

  test('3D math: orbit, dolly, pan and the camera position', function (assert) {
    assert.strictEqual(normalizeAngle(190), -170)
    assert.strictEqual(normalizeAngle(-180), 180)
    const turned = orbit3D(DEFAULT_CAMERA_3D, 360 + 15, 100)
    assert.strictEqual(turned.azimuth, 45)
    assert.strictEqual(turned.elevation, 90, 'elevation stops at 90')
    assert.strictEqual(dolly3D(DEFAULT_CAMERA_3D, 1000).distance, 100, 'distance stops at 100')
    const limited = clamp3D(
      { target: [0, 0, 0], azimuth: 0, elevation: -50, distance: 0.1 },
      { minDistance: 1, maxDistance: 10, minElevation: 0, maxElevation: 80 },
    )
    assert.deepEqual([limited.elevation, limited.distance], [0, 1])
    const front = {
      target: [0, 0, 0] as [number, number, number],
      azimuth: 0,
      elevation: 0,
      distance: 5,
    }
    assert.true(near(cameraPosition(front), [0, 0, 5]), 'the front looks along -Z')
    assert.true(near(cameraPosition({ ...front, azimuth: 90 }), [5, 0, 0]), 'the side is +X')
    const top = cameraPosition({ ...front, elevation: 90 })
    assert.true(top[1] > 4.99 && Math.abs(top[2]) < 0.01, 'the top is above, just short of 90°')
    assert.deepEqual(
      pan3D(front, 1, 2).target,
      [1, 2, 0],
      'right is +X and up is +Y from the front',
    )
    assert.deepEqual(
      pan3D({ ...front, azimuth: 90 }, 1, 0).target,
      [0, 0, -1],
      'from the side, right is -Z',
    )
  })

  test('the machine: a press, a drag past the threshold, a pinch, the wheel', async function (assert) {
    const drags: [number, number, DragInput][] = []
    const zooms: number[] = []
    let ends = 0
    const machine: GestureMachine = gestureMachine(this.owner, {
      drag: (dx, dy, input) => drags.push([dx, dy, input]),
      zoom: factor => zooms.push(factor),
      end: () => ends++,
    })
    const m = machine
    await render(
      <template>
        <div
          id="view"
          style="width: 200px; height: 200px"
          {{gesture m preventContextMenu=true}}
        ></div>
      </template>,
    )
    const view = document.querySelector('#view')!
    assert.strictEqual(machine.state, GestureState.Idle)
    pointer(view, 'pointerdown', 10, 10)
    assert.strictEqual(machine.state, GestureState.Pressed)
    pointer(view, 'pointermove', 12, 10)
    assert.strictEqual(machine.state, GestureState.Pressed, 'under the threshold')
    assert.deepEqual(drags, [])
    pointer(view, 'pointermove', 20, 14)
    assert.strictEqual(machine.state, GestureState.Dragging)
    pointer(view, 'pointermove', 25, 14)
    assert.deepEqual(
      drags.map(([dx, dy, input]) => [dx, dy, input.pan]),
      [
        [10, 4, false],
        [5, 0, false],
      ],
    )
    pointer(view, 'pointerdown', 60, 14, 2)
    assert.strictEqual(machine.state, GestureState.Pinching)
    pointer(view, 'pointermove', 95, 14, 2)
    assert.true(zooms[0]! > 1, 'the two pointers moved apart: zoom in')
    assert.true(drags.at(-1)![2].pan, 'a two-finger move pans')
    pointer(view, 'pointerup', 95, 14, 2)
    assert.strictEqual(machine.state, GestureState.Dragging)
    pointer(view, 'pointerup', 25, 14)
    assert.strictEqual(machine.state, GestureState.Idle)
    assert.strictEqual(ends, 1)
    drags.length = 0
    pointer(view, 'pointerdown', 10, 10, 1, 2)
    pointer(view, 'pointermove', 30, 10, 1, 2)
    pointer(view, 'pointerup', 30, 10, 1, 2)
    assert.true(drags[0]![2].pan, 'the right button pans')
    view.dispatchEvent(new WheelEvent('wheel', { deltaY: -100, bubbles: true, cancelable: true }))
    assert.true(zooms.at(-1)! > 1, 'the wheel up zooms in')
    const menu = new MouseEvent('contextmenu', { bubbles: true, cancelable: true })
    view.dispatchEvent(menu)
    assert.true(menu.defaultPrevented, 'no context menu, so a right drag can pan')
    await settled()
  })
})

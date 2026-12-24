import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { focus, render, rerender, triggerKeyEvent } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { CameraControls, type Camera3D, type CameraPreset } from '@ember-joinery/ember'
import {
  CameraControlsHarness,
  pseudoTranslator,
  setupTranslator,
} from '@ember-joinery/test-support'

const FRONT: Camera3D = { target: [0, 0, 0], azimuth: 0, elevation: 0, distance: 10 }

module('Integration | components | camera-controls', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a named view, its state as text, and a toolbar', async function (assert) {
    await render(
      <template>
        <CameraControls @name="chair" @label="Chair" class="mine" as |cc|>
          <cc.View style="height: 300px" />
          <cc.Toolbar />
        </CameraControls>
      </template>,
    )
    const camera = new CameraControlsHarness('chair')
    assert.dom(camera.element).hasClass('jn-camera-controls').hasClass('mine')
    assert
      .dom(camera.view)
      .hasAttribute('role', 'group')
      .hasAttribute('aria-roledescription', '3D view')
      .hasAttribute('tabindex', '0')
    assert.strictEqual(camera.label, 'Chair')
    assert.deepEqual(camera.state, { target: [0, 0, 0], azimuth: 30, elevation: 20, distance: 5 })
    assert.strictEqual(camera.description, 'Azimuth 30°, elevation 20°, distance 5')
    assert.dom('[data-test-jn-part="state"]', camera.view).hasAttribute('aria-live', 'polite')
    const described = camera.view.getAttribute('aria-describedby')!.split(' ')
    assert.strictEqual(described.length, 2, 'the instructions and the state describe it')
    assert.deepEqual(camera.presets, ['front', 'top', 'side'])
    assert.dom(camera.preset('top')).hasText('Top')
    assert.dom(camera.button('orbit-left')).hasText('Turn left')
    await a11yAudit()
  })

  test('the keyboard pattern', async function (assert) {
    await render(
      <template>
        <CameraControls @label="Chair" @defaultState={{FRONT}} as |cc|>
          <cc.View style="height: 300px" />
        </CameraControls>
      </template>,
    )
    const camera = new CameraControlsHarness()
    assert.true(await camera.press('ArrowRight'), 'the view uses the key')
    assert.strictEqual(camera.state.azimuth, 15, 'right turns the camera right, by 15°')
    await camera.press('ArrowLeft')
    await camera.press('ArrowLeft')
    assert.strictEqual(camera.state.azimuth, -15)
    await camera.press('ArrowUp')
    assert.strictEqual(camera.state.elevation, 15)
    await camera.press('ArrowDown')
    assert.strictEqual(camera.state.elevation, 0)
    await camera.press('0')
    await camera.press('ArrowRight', { shiftKey: true })
    assert.deepEqual(
      camera.state.target,
      [1, 0, 0],
      'Shift and right pans right, by a tenth of the distance',
    )
    await camera.press('ArrowUp', { shiftKey: true })
    assert.deepEqual(camera.state.target, [1, 1, 0])
    await camera.press('+')
    assert.strictEqual(camera.state.distance, 8)
    await camera.press('-')
    assert.strictEqual(camera.state.distance, 10)
    await camera.press('Home')
    assert.deepEqual(camera.state, FRONT, 'Home resets')
    assert.false(await camera.press('a'))
    assert.false(await camera.press('ArrowRight', { metaKey: true }))
    await a11yAudit()
  })

  test('the toolbar, the presets and the limits', async function (assert) {
    await render(
      <template>
        <CameraControls
          @label="Chair"
          @defaultState={{FRONT}}
          @minDistance={{8}}
          @maxDistance={{12}}
          @minElevation={{0}}
          @maxElevation={{30}}
          as |cc|
        >
          <cc.View style="height: 300px" />
          <cc.Toolbar />
        </CameraControls>
      </template>,
    )
    const camera = new CameraControlsHarness()
    await camera.clickButton('orbit-right')
    assert.strictEqual(camera.state.azimuth, 15)
    await camera.clickButton('orbit-up')
    await camera.clickButton('orbit-up')
    assert.strictEqual(camera.state.elevation, 30)
    assert
      .dom(camera.button('orbit-up'))
      .hasAttribute('aria-disabled', 'true', 'it stops at maxElevation')
    await camera.clickButton('zoom-in')
    assert.strictEqual(camera.state.distance, 8)
    assert
      .dom(camera.button('zoom-in'))
      .hasAttribute('aria-disabled', 'true', 'it stops at minDistance')
    await camera.choosePreset('side')
    assert.deepEqual([camera.state.azimuth, camera.state.elevation], [90, 0])
    await camera.choosePreset('top')
    assert.strictEqual(camera.state.elevation, 30, 'Top is held to maxElevation')
    assert.dom(camera.button('orbit-down')).isEnabled()
    await camera.clickButton('pan-left')
    assert.true(camera.state.target[0] !== 0 || camera.state.target[2] !== 0, 'it panned')
    await camera.clickButton('reset')
    assert.deepEqual(camera.state, FRONT)
    await a11yAudit()
  })

  test('drag turns, a right drag or Shift pans, the wheel and a pinch zoom', async function (assert) {
    await render(
      <template>
        <CameraControls @label="Chair" @defaultState={{FRONT}} as |cc|>
          <cc.View style="height: 300px" />
        </CameraControls>
      </template>,
    )
    const camera = new CameraControlsHarness()
    await camera.drag(50, 25)
    assert.deepEqual(
      [camera.state.azimuth, camera.state.elevation],
      [-20, 10],
      '0.4° for each pixel',
    )
    await camera.press('0')
    await camera.drag(30, 0, { button: 2 })
    assert.deepEqual(camera.state.target, [-1, 0, 0], 'the scene follows the pointer')
    await camera.drag(0, 30, { shiftKey: true })
    assert.deepEqual(camera.state.target, [-1, 1, 0])
    await camera.wheel(-100)
    assert.true(camera.state.distance < 10, `the wheel zooms in (${camera.state.distance})`)
    const distance = camera.state.distance
    await camera.pinch(50, 100)
    assert.true(camera.state.distance < distance, 'spreading two fingers zooms in')
  })

  test('controlled, and custom presets', async function (assert) {
    class Model {
      @tracked state: Camera3D = FRONT
    }
    const model = new Model()
    const update = (state: Camera3D) => (model.state = state)
    const presets: CameraPreset[] = [
      { name: 'back', label: 'Back', state: { azimuth: 180, elevation: 0 } },
      { name: 'close', label: 'Close up', state: { distance: 2 } },
    ]
    await render(
      <template>
        <CameraControls
          @label="Chair"
          @state={{model.state}}
          @onChange={{update}}
          @presets={{presets}}
          as |cc|
        >
          <cc.View style="height: 300px" />
          <cc.Toolbar />
          <p id="text">{{cc.description}}</p>
        </CameraControls>
      </template>,
    )
    const camera = new CameraControlsHarness()
    assert.deepEqual(camera.presets, ['back', 'close'])
    await camera.choosePreset('back')
    assert.strictEqual(model.state.azimuth, 180)
    await camera.choosePreset('close')
    assert.deepEqual(model.state, { target: [0, 0, 0], azimuth: 180, elevation: 0, distance: 2 })
    model.state = { ...FRONT, azimuth: 45 }
    await rerender()
    assert.dom('#text').hasText('Azimuth 45°, elevation 0°, distance 10')
  })

  test('@disabled', async function (assert) {
    await render(
      <template>
        <CameraControls @label="Chair" @disabled={{true}} as |cc|>
          <cc.View style="height: 300px" />
          <cc.Toolbar />
        </CameraControls>
      </template>,
    )
    const camera = new CameraControlsHarness()
    assert.dom(camera.view).hasAttribute('tabindex', '-1')
    assert.dom(camera.button('reset')).isDisabled()
    assert.dom(camera.preset('front')).isDisabled()
    await camera.drag(50, 0)
    assert.strictEqual(camera.state.azimuth, 30)
    await a11yAudit()
  })

  test('right to left: the arrows turn the way they point; the toolbar starts on the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl">
            <CameraControls @label="Chair" @defaultState={{FRONT}} as |cc|>
              <cc.View style="height: 300px" />
              <cc.Toolbar />
            </CameraControls>
          </div>
        </DirectionProvider>
      </template>,
    )
    const camera = new CameraControlsHarness()
    await camera.press('ArrowRight')
    assert.strictEqual(camera.state.azimuth, 15)
    const first = camera.button('orbit-left').getBoundingClientRect()
    const last = camera.button('reset').getBoundingClientRect()
    assert.true(first.left > last.left)
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function (assert) {
      await render(
        <template>
          <CameraControls @label="⟦chair⟧" as |cc|>
            <cc.View style="height: 300px" />
            <cc.Toolbar />
          </CameraControls>
        </template>,
      )
      assert.deepEqual(unlocalized(), [])
      await a11yAudit()
    })
  })

  test('the toolbar is a WAI-ARIA toolbar: one tab stop, arrows move between buttons', async function (assert) {
    await render(
      <template>
        <CameraControls @label="Chair" as |cc|>
          <cc.View style="height: 300px" />
          <cc.Toolbar />
        </CameraControls>
      </template>,
    )
    const camera = new CameraControlsHarness()
    const bar = camera.element.querySelector('[data-test-jn-part="toolbar"]')!
    assert.dom(bar).hasAttribute('role', 'toolbar')
    const tabStops = [bar, ...bar.querySelectorAll('button')].filter(
      el => (el as HTMLElement).tabIndex === 0,
    )
    assert.strictEqual(tabStops.length, 1, 'one tab stop')
    await focus(camera.button('orbit-left'))
    await triggerKeyEvent(camera.button('orbit-left'), 'keydown', 'ArrowRight')
    assert.dom(camera.button('orbit-up')).isFocused('ArrowRight moves to the next button')
    await triggerKeyEvent(camera.button('orbit-up'), 'keydown', 'End')
    assert.dom(camera.button('reset')).isFocused('End goes to the last')
    await a11yAudit()
  })
})

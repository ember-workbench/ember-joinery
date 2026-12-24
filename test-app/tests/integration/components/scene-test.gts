import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import type { Scene as ThreeScene } from 'three'
import { PerspectiveCamera } from 'three'
import { CameraControls, type Camera3D } from '@ember-joinery/ember'
import {
  applyCamera,
  hasWebGL,
  messages,
  Scene,
  type CreateRenderer,
  type SceneRenderer,
} from '@ember-joinery/scene'
import { SceneHarness } from '@ember-joinery/scene/test-support'
import {
  CameraControlsHarness,
  pseudoTranslator,
  setupTranslator,
} from '@ember-joinery/test-support'

const FRONT: Camera3D = { target: [0, 0, 0], azimuth: 0, elevation: 0, distance: 5 }
const near = (a: number[], b: number[]) => a.every((n, i) => Math.abs(n - b[i]!) < 1e-6)

/** A renderer that draws nothing and records each call, for a browser with no GPU. */
class FakeRenderer implements SceneRenderer {
  frames: { position: number[]; aspect: number }[] = []
  sizes: [number, number][] = []
  disposed = false
  setPixelRatio() {}
  setSize(width: number, height: number) {
    this.sizes.push([width, height])
  }
  render(_scene: ThreeScene, camera: PerspectiveCamera) {
    this.frames.push({ position: camera.position.toArray(), aspect: camera.aspect })
  }
  dispose() {
    this.disposed = true
  }
}

const noWebGL: CreateRenderer = () => {
  throw new Error('Error creating WebGL context.')
}

module('Integration | components | scene', function (hooks) {
  setupRenderingTest(hooks)

  test('applyCamera maps a Camera3D to a Three.js camera', function (assert) {
    const camera = new PerspectiveCamera()
    applyCamera(camera, FRONT)
    assert.true(near(camera.position.toArray(), [0, 0, 5]), 'the front is on +Z')
    const direction = camera.getWorldDirection(camera.position.clone())
    assert.true(near(direction.toArray(), [0, 0, -1]), 'and looks along -Z, at the target')
    applyCamera(camera, { target: [1, 2, 3], azimuth: 90, elevation: 0, distance: 2 })
    assert.true(near(camera.position.toArray(), [3, 2, 3]), 'the side is +X of the target')
    applyCamera(camera, { ...FRONT, elevation: 90 })
    assert.true(camera.position.y > 4.99, 'the top is above the target')
    assert.true(Number.isFinite(camera.quaternion.x), 'with a defined view straight down')
  })

  test('with no WebGL it shows a translated fallback, and the controls stay', async function (assert) {
    await render(
      <template>
        <CameraControls @label="Chair" @name="chair" @defaultState={{FRONT}} as |cc|>
          <cc.View style="height: 300px">
            <Scene @name="chair" @state={{cc.state}} @createRenderer={{noWebGL}} />
          </cc.View>
          <cc.Toolbar />
        </CameraControls>
      </template>,
    )
    const scene = new SceneHarness('chair')
    assert.false(scene.isAvailable)
    assert.true(scene.hasFallback)
    assert.strictEqual(scene.fallbackText, messages.fallback.message)
    const camera = new CameraControlsHarness('chair')
    await camera.clickButton('orbit-right')
    assert.strictEqual(camera.state.azimuth, 15, 'the toolbar still works')
    await a11yAudit()
  })

  test('@fallback replaces the message', async function (assert) {
    await render(
      <template>
        <div style="position: relative; height: 200px">
          <Scene @fallback="No 3D here." @createRenderer={{noWebGL}} />
        </div>
      </template>,
    )
    assert.strictEqual(new SceneHarness().fallbackText, 'No 3D here.')
  })

  test('the browser decides when no renderer is given', async function (assert) {
    await render(
      <template>
        <div style="position: relative; height: 200px"><Scene /></div>
      </template>,
    )
    const scene = new SceneHarness()
    // The test Chrome runs without a GPU, so this is usually the fallback; either way it agrees
    // with the probe.
    assert.strictEqual(scene.isAvailable, hasWebGL())
    assert.strictEqual(scene.hasFallback, !hasWebGL())
    await a11yAudit()
  })

  test('it draws a frame for each change of the camera, sized to its canvas', async function (assert) {
    class Model {
      @tracked state: Camera3D = FRONT
      @tracked fov = 50
    }
    const model = new Model()
    const renderer = new FakeRenderer()
    const create: CreateRenderer = () => renderer
    await render(
      <template>
        <div style="position: relative; width: 400px; height: 200px">
          <Scene
            @name="model"
            @label="A model"
            @state={{model.state}}
            @fov={{model.fov}}
            @createRenderer={{create}}
          />
        </div>
      </template>,
    )
    const scene = new SceneHarness('model')
    assert.true(scene.isAvailable)
    assert.dom(scene.canvas).hasAttribute('role', 'img').hasAttribute('aria-label', 'A model')
    assert.deepEqual(renderer.sizes.at(-1), [400, 200], 'the renderer takes the canvas size')
    const first = renderer.frames.at(-1)!
    assert.true(near(first.position, [0, 0, 5]))
    assert.strictEqual(first.aspect, 2)
    const count = renderer.frames.length
    model.state = { ...FRONT, azimuth: 90 }
    await rerender()
    assert.strictEqual(renderer.frames.length, count + 1, 'one frame for the change')
    assert.true(near(renderer.frames.at(-1)!.position, [5, 0, 0]))
    await a11yAudit()
  })

  test('inside CameraControls, a key moves the camera it draws with', async function (assert) {
    const renderer = new FakeRenderer()
    const create: CreateRenderer = () => renderer
    await render(
      <template>
        <CameraControls @label="Chair" @defaultState={{FRONT}} as |cc|>
          <cc.View style="height: 300px">
            <Scene @state={{cc.state}} @createRenderer={{create}} />
          </cc.View>
        </CameraControls>
      </template>,
    )
    const camera = new CameraControlsHarness()
    await camera.press('ArrowUp', { shiftKey: true })
    assert.deepEqual(camera.state.target, [0, 0.5, 0])
    assert.true(near(renderer.frames.at(-1)!.position, [0, 0.5, 5]), 'the scene drew the pan')
    assert.dom('canvas').hasAttribute('aria-hidden', 'true', 'the view names it, not the canvas')
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('the fallback goes through the translator', async function (assert) {
      await render(
        <template>
          <div style="position: relative; height: 200px">
            <Scene @createRenderer={{noWebGL}} />
          </div>
        </template>,
      )
      assert.deepEqual(unlocalized(), [])
      assert.strictEqual(new SceneHarness().fallbackText, pseudoTranslator.t(messages.fallback))
    })
  })
})

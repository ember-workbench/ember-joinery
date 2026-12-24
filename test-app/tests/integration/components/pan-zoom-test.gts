import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { click, focus, render, rerender, triggerKeyEvent } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { PanZoom } from '@ember-joinery/ember'
import { PanZoomHarness } from '@ember-joinery/test-support'
import type { Camera2D } from '@ember-joinery/primitives/gesture'

const PLAN = 'width: 800px; height: 600px'

module('Integration | components | pan-zoom', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a named, described view and a toolbar', async function (assert) {
    await render(
      <template>
        <PanZoom @name="plan" @label="Floor plan" class="mine" as |pz|>
          <pz.Content style="width: 400px; height: 300px">
            <div style={{PLAN}}>Plan</div>
          </pz.Content>
          <pz.Toolbar />
        </PanZoom>
      </template>,
    )
    const plan = new PanZoomHarness('plan')
    assert
      .dom(plan.element)
      .hasClass('jn-pan-zoom')
      .hasClass('mine')
      .hasAttribute('data-slot', 'pan-zoom')
    assert
      .dom(plan.viewport)
      .hasAttribute('role', 'group')
      .hasAttribute('tabindex', '0')
      .hasAttribute('aria-roledescription', 'pan and zoom view')
    assert.strictEqual(plan.label, 'Floor plan')
    assert.true(plan.instructions.startsWith('Drag or use the wheel'), plan.instructions)
    assert
      .dom(plan.toolbar)
      .hasAttribute('role', 'toolbar')
      .hasAttribute('aria-label', 'View controls')
    assert.dom('output', plan.toolbar).hasAttribute('aria-live', 'polite')
    assert.strictEqual(plan.zoomLevel, 'Zoom 100%')
    assert.deepEqual(plan.state, { x: 0, y: 0, zoom: 1 })
    assert.dom(plan.button('zoom-in')).hasText('Zoom in')
    await a11yAudit()
  })

  test('the keyboard pattern: arrows pan, plus and minus zoom, 0 resets', async function (assert) {
    await render(
      <template>
        <PanZoom @label="Floor plan" @step={{50}} as |pz|>
          <pz.Content style="width: 400px; height: 300px"><div style={{PLAN}}></div></pz.Content>
          <pz.Toolbar />
        </PanZoom>
      </template>,
    )
    const plan = new PanZoomHarness()
    assert.true(await plan.press('ArrowRight'), 'the view uses the key')
    assert.deepEqual(plan.state, { x: -50, y: 0, zoom: 1 }, 'right shows more of the right')
    await plan.press('ArrowDown')
    assert.deepEqual(plan.state, { x: -50, y: -50, zoom: 1 })
    await plan.press('ArrowLeft')
    await plan.press('ArrowUp')
    assert.deepEqual(plan.state, { x: 0, y: 0, zoom: 1 })
    await plan.press('+')
    assert.strictEqual(plan.zoom, 1.25)
    assert.strictEqual(plan.zoomLevel, 'Zoom 125%')
    await plan.press('-')
    assert.strictEqual(plan.zoom, 1)
    await plan.press('ArrowRight')
    await plan.press('0')
    assert.deepEqual(plan.state, { x: 0, y: 0, zoom: 1 }, '0 resets')
    assert.false(await plan.press('a'), 'other keys are left alone')
    assert.false(await plan.press('ArrowRight', { ctrlKey: true }), 'a key with Ctrl is left alone')
    await a11yAudit()
  })

  test('the toolbar does each action with a click, and stops at the limits', async function (assert) {
    await render(
      <template>
        <PanZoom @label="Floor plan" @minZoom={{0.5}} @maxZoom={{2}} as |pz|>
          <pz.Content style="width: 400px; height: 300px"><div style={{PLAN}}></div></pz.Content>
          <pz.Toolbar />
        </PanZoom>
      </template>,
    )
    const plan = new PanZoomHarness()
    await plan.clickButton('pan-right')
    assert.deepEqual(plan.state, { x: -40, y: 0, zoom: 1 }, 'the default step is 40px')
    await plan.clickButton('pan-down')
    await plan.clickButton('pan-left')
    await plan.clickButton('pan-up')
    assert.deepEqual(plan.state, { x: 0, y: 0, zoom: 1 })
    for (let i = 0; i < 4; i++) await plan.clickButton('zoom-in')
    assert.strictEqual(plan.zoom, 2, 'it stops at maxZoom')
    assert
      .dom(plan.button('zoom-in'))
      .hasAttribute('aria-disabled', 'true')
      .isNotDisabled('it keeps focus')
    await plan.clickButton('reset')
    for (let i = 0; i < 4; i++) await plan.clickButton('zoom-out')
    assert.strictEqual(plan.zoom, 0.5, 'it stops at minZoom')
    assert.dom(plan.button('zoom-out')).hasAttribute('aria-disabled', 'true')
    await plan.clickButton('fit')
    assert.strictEqual(plan.zoom, 0.5, 'an 800 × 600 plan fits a 400 × 300 view at 50%')
    await a11yAudit()
  })

  test('drag pans, the wheel and a pinch zoom', async function (assert) {
    await render(
      <template>
        <PanZoom @label="Floor plan" as |pz|>
          <pz.Content style="width: 400px; height: 300px"><div style={{PLAN}}></div></pz.Content>
        </PanZoom>
      </template>,
    )
    const plan = new PanZoomHarness()
    await plan.drag(30, -20)
    assert.deepEqual(plan.state, { x: 30, y: -20, zoom: 1 }, 'the content follows the pointer')
    await plan.drag(2, 0)
    assert.deepEqual(
      plan.state,
      { x: 30, y: -20, zoom: 1 },
      'a move under the threshold is a click',
    )
    await plan.wheel(-100)
    assert.true(plan.zoom > 1, `the wheel zooms in (${plan.zoom})`)
    const zoom = plan.zoom
    await plan.pinch(100, 50)
    assert.true(plan.zoom < zoom, `pinching in zooms out (${plan.zoom})`)
  })

  test('controlled: @state and @onChange', async function (assert) {
    class Model {
      @tracked state: Camera2D = { x: 10, y: 10, zoom: 2 }
    }
    const model = new Model()
    const seen: Camera2D[] = []
    const onChange = (state: Camera2D) => {
      seen.push(state)
      model.state = state
    }
    await render(
      <template>
        <PanZoom @label="Floor plan" @state={{model.state}} @onChange={{onChange}} as |pz|>
          <pz.Content style="width: 400px; height: 300px"><div style={{PLAN}}></div></pz.Content>
          <pz.Toolbar />
        </PanZoom>
      </template>,
    )
    const plan = new PanZoomHarness()
    assert.deepEqual(plan.state, { x: 10, y: 10, zoom: 2 })
    await plan.clickButton('pan-right')
    assert.deepEqual(seen, [{ x: -30, y: 10, zoom: 2 }])
    model.state = { x: 0, y: 0, zoom: 4 }
    await rerender()
    assert.strictEqual(plan.zoomLevel, 'Zoom 400%')
  })

  test('@defaultState sets where it starts and where Reset goes', async function (assert) {
    const start = { x: -100, y: -50, zoom: 1.5 }
    await render(
      <template>
        <PanZoom @label="Floor plan" @defaultState={{start}} as |pz|>
          <pz.Content style="width: 400px; height: 300px"><div style={{PLAN}}></div></pz.Content>
          <pz.Toolbar />
        </PanZoom>
      </template>,
    )
    const plan = new PanZoomHarness()
    assert.deepEqual(plan.state, start)
    await plan.press('ArrowRight')
    await plan.clickButton('reset')
    assert.deepEqual(plan.state, start)
  })

  test('@disabled: no keys, no gestures, no buttons', async function (assert) {
    await render(
      <template>
        <PanZoom @label="Floor plan" @disabled={{true}} as |pz|>
          <pz.Content style="width: 400px; height: 300px"><div style={{PLAN}}></div></pz.Content>
          <pz.Toolbar />
        </PanZoom>
      </template>,
    )
    const plan = new PanZoomHarness()
    assert.true(plan.isDisabled)
    assert.dom(plan.viewport).hasAttribute('tabindex', '-1')
    assert.dom(plan.button('pan-left')).isDisabled()
    await plan.drag(50, 50)
    await plan.wheel(-200)
    assert.deepEqual(plan.state, { x: 0, y: 0, zoom: 1 })
    await a11yAudit()
  })

  test('right to left: arrows pan the way they point, and the toolbar follows the reading direction', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl">
            <PanZoom @label="Floor plan" as |pz|>
              <pz.Content style="width: 400px; height: 300px"><div
                  style={{PLAN}}
                ></div></pz.Content>
              <pz.Toolbar />
            </PanZoom>
          </div>
        </DirectionProvider>
      </template>,
    )
    const plan = new PanZoomHarness()
    await plan.press('ArrowRight')
    assert.deepEqual(plan.state, { x: -40, y: 0, zoom: 1 })
    const zoomOut = plan.button('zoom-out').getBoundingClientRect()
    const zoomIn = plan.button('zoom-in').getBoundingClientRect()
    assert.true(zoomOut.left > zoomIn.left, 'the first button is on the right')
    await a11yAudit()
  })

  test('it yields the actions and the state', async function (assert) {
    await render(
      <template>
        <PanZoom @label="Floor plan" as |pz|>
          <pz.Content style="width: 400px; height: 300px"><div style={{PLAN}}></div></pz.Content>
          <button type="button" id="mine" {{on "click" pz.zoomIn}}>Closer</button>
          <span id="zoom">{{pz.state.zoom}}</span>
        </PanZoom>
      </template>,
    )
    await click('#mine')
    assert.dom('#zoom').hasText('1.25')
  })

  test('the toolbar is a WAI-ARIA toolbar: one tab stop, arrows move between buttons', async function (assert) {
    await render(
      <template>
        <PanZoom @label="Floor plan" as |pz|>
          <pz.Content style="width: 400px; height: 300px">
            <div style={{PLAN}}>Plan</div>
          </pz.Content>
          <pz.Toolbar />
        </PanZoom>
      </template>,
    )
    const plan = new PanZoomHarness()
    const bar = plan.element.querySelector('[data-test-jn-part="toolbar"]')!
    assert.dom(bar).hasAttribute('role', 'toolbar')
    const tabStops = [bar, ...bar.querySelectorAll('button')].filter(
      el => (el as HTMLElement).tabIndex === 0,
    )
    assert.strictEqual(tabStops.length, 1, 'one tab stop')
    await focus(plan.button('zoom-out'))
    await triggerKeyEvent(plan.button('zoom-out'), 'keydown', 'ArrowRight')
    assert.dom(plan.button('zoom-in')).isFocused('ArrowRight moves to the next button')
    await triggerKeyEvent(plan.button('zoom-in'), 'keydown', 'End')
    assert.dom(plan.button('reset')).isFocused('End goes to the last')
    await a11yAudit()
  })
})

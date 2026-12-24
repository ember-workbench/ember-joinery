import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { click, render, settled, waitUntil } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  AppShell,
  CameraCapture,
  RailAction,
  RailButton,
  ShellMenuItems,
  ShellToolbarItems,
} from '@ember-joinery/ember'
import {
  CameraCaptureHarness,
  POSTURE_INPUTS as P,
  RailActionHarness,
  RailButtonHarness,
  ShellSurfaceHarness,
  ShellToolbarHarness,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'
import { ShellPage, cssBox as box, near } from 'test-app/tests/helpers/harnesses/components/shell'

class State {
  @tracked menu = false
  @tracked modal = false
  /** Whether the page still has the button that starts the work. */
  @tracked hasStart = true

  set = (flag: 'menu' | 'modal', open: boolean): void => {
    this[flag] = open
  }
  /** The work of a routed app: the button goes, and the surface opens a moment later. */
  start = (): void => {
    this.hasStart = false
    setTimeout(() => (this.modal = true), 150)
  }
}

/** A touch at the middle of `control`, as the strip gives it: `<html>` is its target. */
function touch(type: 'pointerdown' | 'pointerup', control: Element): void {
  const { left, top, width, height } = control.getBoundingClientRect()
  document.documentElement.dispatchEvent(
    new PointerEvent(type, {
      clientX: left + width / 2,
      clientY: top + height / 2,
      bubbles: true,
      pointerType: 'touch',
    }),
  )
}

const scaleOf = (control: Element) => new DOMMatrix(getComputedStyle(control).transform).a

module('Integration | components | shell | the press of a control', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.closedPortrait)

  test('a fast tap shows the whole press, also on a control whose set goes and on one that stays', async function () {
    const state = new State()
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Toolbar>
            <RailButton @name="menu" @label="Menu" {{on "click" (fn state.set "menu" true)}} />
          </shell.Toolbar>
          <shell.Main>
            <ShellToolbarItems>
              <RailAction
                @name="camera"
                @label="Camera"
                {{on "click" (fn state.set "modal" true)}}
              />
            </ShellToolbarItems>
          </shell.Main>
          <shell.Menu
            @name="menu"
            @label="Studio"
            @open={{state.menu}}
            @onOpenChange={{fn state.set "menu"}}
          >
            <ShellMenuItems><RailButton @label="Menu" /></ShellMenuItems>
            <p>Studio</p>
          </shell.Menu>
          <shell.Modal
            @name="capture"
            @label="Camera"
            @open={{state.modal}}
            @onOpenChange={{fn state.set "modal"}}
          >
            <:rail as |modal|>
              <RailButton @name="close" @label="Close" {{on "click" modal.close}} />
            </:rail>
            <:default><p>The camera</p></:default>
          </shell.Modal>
        </AppShell>
      </template>,
    )
    const rail = new ShellToolbarHarness()
    const camera = new RailActionHarness('camera')
    const action = camera.element
    // A fast tap: the finger is up in the same moment.
    touch('pointerdown', action)
    touch('pointerup', action)
    await waitUntil(() => rail.railSet === 'modal')
    // The set of the action went, and the action is down and shows until its press is done.
    await camera.attributeOf('element', 'data-down').should.equal('')
    await camera.styleOf('element', 'opacity').should.equal('1')
    await waitUntil(() => scaleOf(action) < 0.95)
    await settled()
    await camera.attributeOf('element', 'data-down').should.be.null()
    // the surface grows from the action, in its colour
    const modal = new ShellSurfaceHarness('capture')
    await the(modal.origin).should.not.be.null()
    await modal.attributeOf('element', 'data-from-action').should.equal('')

    await new RailButtonHarness('close').press()
    // A control that stays in its place while the set changes shows the press too.
    const menu = new RailButtonHarness('menu').element
    touch('pointerdown', menu)
    touch('pointerup', menu)
    await waitUntil(() => rail.railSet === 'menu')
    await the(rail.keptNames.includes('Menu')).should.be.true()
    await waitUntil(() => scaleOf(menu) < 0.95)
    await settled()
    await a11yAudit()
  })

  test('a surface that opens a moment after the press grows from the control, also when the control is gone', async function () {
    const state = new State()
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Main>
            {{#if state.hasStart}}
              <button type="button" class="start" {{on "click" state.start}}>New at a cafe</button>
            {{/if}}
          </shell.Main>
          <shell.Modal
            @name="capture"
            @label="Camera"
            @open={{state.modal}}
            @onOpenChange={{fn state.set "modal"}}
          ><p>The camera</p></shell.Modal>
        </AppShell>
      </template>,
    )
    const shell = new ShellPage('app')
    const start = shell.main.querySelector('.start')!
    const from = box(start)
    const root = box(shell.element)
    await click(start)
    // the control is gone, and the surface is not open yet
    await the(start.isConnected).should.be.false()
    const modal = new ShellSurfaceHarness('capture')
    await waitUntil(() => modal.exists, { timeout: 2000 })
    const origin = modal.origin!
    await the(near(origin.x, from.left + from.width / 2 - root.left)).should.be.true()
    await the(near(origin.y, from.top + from.height / 2 - root.top)).should.be.true()
    await a11yAudit()
  })

  test('a control of the camera has the press of the shell', async function () {
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Main><CameraCapture @name="camera" /></shell.Main>
        </AppShell>
      </template>,
    )
    const camera = new CameraCaptureHarness('camera')
    const button = camera.element.querySelector('button')!
    button.dispatchEvent(new PointerEvent('pointerdown', { bubbles: true, pointerType: 'touch' }))
    await the(button.hasAttribute('data-down')).should.be.true()
    await waitUntil(() => scaleOf(button) < 0.95)
    button.dispatchEvent(new PointerEvent('pointerup', { bubbles: true, pointerType: 'touch' }))
    await settled()
    await the(button.hasAttribute('data-down')).should.be.false()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, settled, triggerKeyEvent } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  AppShellHarness,
  POSTURE_INPUTS,
  RailActionHarness,
  RailGroupHarness,
  RailTabsHarness,
  ShellSurfaceHarness,
  setupDevicePosture,
} from '@ember-joinery/test-support'
import WebDeviceShell from 'docs-app/examples/web-device-shell'

/** The accessible name of each control: its `aria-label`, else its text. */
const names = (elements: Iterable<Element>) =>
  [...elements].map(
    element =>
      element.getAttribute('aria-label') ??
      element.querySelector('[role="tablist"]')?.getAttribute('aria-label') ??
      (element.textContent ?? '').trim(),
  )

/** The button with this name in `within`, or `undefined`. */
const button = (within: Element, name: string) =>
  Array.from(within.querySelectorAll('button')).find(
    candidate => (candidate.textContent ?? '').trim() === name,
  )

const escape = () => triggerKeyEvent(document.activeElement ?? document.body, 'keydown', 'Escape')

module('Example | web-device-shell | on the closed Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the rail has the controls of the page, in the order of the lab', async function (assert) {
    await render(<template><WebDeviceShell /></template>)
    const shell = new AppShellHarness('device-shell')
    const rail = shell.shellToolbar
    assert.strictEqual(shell.chrome, 'rail')
    assert.deepEqual(names(rail.setControls()), ['Menu', 'Post', 'Sections', 'Camera'])
    assert.deepEqual(new RailGroupHarness('post').commands, ['New post', 'Preview', 'More'])
    assert.dom('h1').hasText('Posts')

    await new RailTabsHarness('sections').select('Cafes')
    assert.dom('h1').hasText('Cafes', 'a tab shows its page')
    await a11yAudit()
  })

  test('the menu has its own rail set, and the menu button and the main action stay in place', async function (assert) {
    await render(<template><WebDeviceShell /></template>)
    const shell = new AppShellHarness('device-shell')
    const rail = shell.shellToolbar
    await click(rail.setControls()[0]!)
    const menu = new ShellSurfaceHarness('menu')
    assert.true(menu.isOpen)
    assert.strictEqual(rail.railSet, 'menu')
    assert.deepEqual(names(rail.setControls()), ['Menu', 'Settings', 'Account', 'Search', 'Camera'])
    assert.deepEqual(names(rail.kept), ['Menu', 'Camera', 'Menu', 'Camera'], 'in both sets')
    assert.strictEqual(button(menu.element, 'Close'), undefined, 'the rail closes the menu')
    await a11yAudit()

    await click(rail.setControls()[0]!)
    assert.false(menu.exists, 'the menu button closes the menu')
    assert.strictEqual(rail.railSet, 'main')
  })

  test('each command opens its surface, and Escape closes it', async function (assert) {
    await render(<template><WebDeviceShell /></template>)
    const rail = new AppShellHarness('device-shell').shellToolbar
    const [newPost, preview] = new RailGroupHarness('post').element.querySelectorAll('button')

    await click(newPost!)
    const sheet = new ShellSurfaceHarness('new-post')
    assert.strictEqual(sheet.kind, 'sheet')
    assert.strictEqual(rail.railSet, 'main', 'the rail stays under a sheet')
    await a11yAudit()
    await escape()
    assert.false(sheet.exists)

    await click(preview!)
    const takeOver = new ShellSurfaceHarness('preview')
    assert.strictEqual(takeOver.kind, 'takeOver')
    assert.strictEqual(rail.railSet, 'none', 'a take-over has no rail')
    await click(button(takeOver.element, 'Close')!)
    assert.false(takeOver.exists, 'its own button closes it')

    await new RailActionHarness('camera').press()
    assert.strictEqual(new ShellSurfaceHarness('camera').kind, 'modal')
    assert.strictEqual(rail.railSet, 'modal')
    assert.deepEqual(names(rail.setControls()), ['Close', 'Lens', 'Shutter'])
    await a11yAudit()
    await click(rail.setControls()[0]!)
    assert.strictEqual(rail.railSet, 'main')
  })

  test('the context menu takes the place of its group', async function (assert) {
    await render(<template><WebDeviceShell /></template>)
    const post = new RailGroupHarness('post')
    await post.toggleMenu()
    const rows = Array.from(post.menu!.querySelectorAll('[role="menuitem"]'))
    assert.deepEqual(names(rows), [
      'New post',
      'Preview',
      'Pin',
      'Find',
      'Share',
      'Rename',
      'Delete',
    ])
    await a11yAudit()
    await click(rows[0]!)
    assert.false(post.isMenuOpen)
    assert.true(new ShellSurfaceHarness('new-post').isOpen, 'a row of the group runs its command')
  })

  test('with no strip the controls float, and the menu is a column with its own Close', async function (assert) {
    await render(<template><WebDeviceShell /></template>)
    posture.set(POSTURE_INPUTS.phone)
    await settled()
    const shell = new AppShellHarness('device-shell')
    assert.strictEqual(shell.chrome, 'floating')
    await click(shell.shellToolbar.setControls()[0]!)
    const menu = new ShellSurfaceHarness('menu')
    assert.strictEqual(button(shell.element, 'Settings'), undefined, 'no rail set with no strip')
    await a11yAudit()
    await click(button(menu.element, 'Close')!)
    assert.false(menu.exists)
  })

  test('on a desktop the controls are a bar with names', async function (assert) {
    await render(<template><WebDeviceShell /></template>)
    posture.set(POSTURE_INPUTS.desktop)
    await settled()
    const shell = new AppShellHarness('device-shell')
    assert.strictEqual(shell.chrome, 'bar')
    assert.false(shell.hasShellToolbar)
    assert.true(shell.main.contains(new RailActionHarness('camera').element), 'in place')
    assert.dom(new RailActionHarness('camera').element).hasText('Camera')
    await a11yAudit()
  })
})

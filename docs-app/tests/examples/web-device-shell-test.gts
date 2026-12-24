import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  POSTURE_INPUTS,
  RailActionHarness,
  RailGroupHarness,
  RailTabsHarness,
  ShellReadoutHarness,
  ShellStackHarness,
  ShellSurfaceHarness,
  setupDevicePosture,
} from '@ember-joinery/test-support'
import WebDeviceShell from 'docs-app/examples/web-device-shell'
import { DeviceShell } from 'docs-app/tests/helpers/harnesses/examples/web-device-shell'

module('Example | web-device-shell | on the closed Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the rail has the controls of the page, in the order of the lab', async function () {
    await render(<template><WebDeviceShell /></template>)
    const shell = new DeviceShell()
    const rail = shell.shellToolbar
    await shell.read('chrome').should.equal('rail')
    await rail.read('setControlNames').should.eql(['Menu', 'Post', 'Sections', 'Camera'])
    await new RailGroupHarness('post').read('commands').should.eql(['New post', 'Preview', 'More'])
    await shell.read('heading').should.equal('Posts')

    await new RailTabsHarness('sections').select('Cafes')
    // a tab shows its page
    await shell.read('heading').should.equal('Cafes')
    await a11yAudit()
  })

  test('the menu has its own rail set, and the menu button and the main action stay in place', async function () {
    await render(<template><WebDeviceShell /></template>)
    const rail = new DeviceShell().shellToolbar
    await rail.press('Menu')
    const menu = new ShellSurfaceHarness('menu')
    await menu.read('isOpen').should.be.true()
    await rail.read('railSet').should.equal('menu')
    await rail
      .read('setControlNames')
      .should.eql(['Menu', 'Settings', 'Account', 'Search', 'Camera'])
    // in both sets
    await rail.read('keptNames').should.eql(['Menu', 'Camera', 'Menu', 'Camera'])
    // the rail closes the menu
    await menu.read('buttons').should.not.include('Close')
    await a11yAudit()

    await rail.press('Menu')
    // the menu button closes the menu
    await menu.read('exists').should.be.false()
    await rail.read('railSet').should.equal('main')
  })

  test('each command opens its surface, and Escape closes it', async function () {
    await render(<template><WebDeviceShell /></template>)
    const shell = new DeviceShell()
    const rail = shell.shellToolbar
    const post = new RailGroupHarness('post')

    await post.run('New post')
    const sheet = new ShellSurfaceHarness('new-post')
    await sheet.read('kind').should.equal('sheet')
    // the rail stays under a sheet
    await rail.read('railSet').should.equal('main')
    await a11yAudit()
    await shell.pressEscape()
    await sheet.read('exists').should.be.false()

    await post.run('Preview')
    const takeOver = new ShellSurfaceHarness('preview')
    await takeOver.read('kind').should.equal('takeOver')
    // a take-over has no rail
    await rail.read('railSet').should.equal('none')
    await takeOver.press('Close')
    // its own button closes it
    await takeOver.read('exists').should.be.false()

    await new RailActionHarness('camera').press()
    await new ShellSurfaceHarness('camera').read('kind').should.equal('modal')
    await rail.read('railSet').should.equal('modal')
    await rail.read('setControlNames').should.eql(['Close', 'Lens', 'Steps', 'Shutter'])
    await a11yAudit()
    await rail.press('Close')
    await rail.read('railSet').should.equal('main')
  })

  test('a touch in the strip can reach each control of the rail', async function () {
    await render(<template><WebDeviceShell /></template>)
    await new DeviceShell().shellToolbar.read('stripFaults').should.eql([])
    await a11yAudit()
  })

  test('with readout=1 in the address, one line says what the rail holds', async function () {
    const address = location.href
    history.replaceState(null, '', `${location.pathname}?readout=1`)
    try {
      await render(<template><WebDeviceShell /></template>)
      const readout = new ShellReadoutHarness()
      // The line is as much as 500 ms old.
      await waitUntil(() => readout.line.includes('main*'), { timeout: 2000 })
      await readout.read('line').should.match(/^rail closedPortrait page in\d+ out\d+ \| main\*:/)
      await a11yAudit()
    } finally {
      history.replaceState(null, '', address)
    }
  })

  test('the context menu takes the place of its group', async function () {
    await render(<template><WebDeviceShell /></template>)
    const post = new RailGroupHarness('post')
    await post.toggleMenu()
    await post
      .read('menuItems')
      .should.eql(['New post', 'Preview', 'Pin', 'Find', 'Share', 'Rename', 'Delete'])
    await a11yAudit()
    await post.pick('New post')
    await post.read('isMenuOpen').should.be.false()
    // a row of the group runs its command
    await new ShellSurfaceHarness('new-post').read('isOpen').should.be.true()
  })

  test('with no strip the controls float, and the menu is a column with its own Close', async function () {
    await render(<template><WebDeviceShell /></template>)
    posture.set(POSTURE_INPUTS.phone)
    await settled()
    const shell = new DeviceShell()
    await shell.read('chrome').should.equal('floating')
    await shell.shellToolbar.press('Menu')
    const menu = new ShellSurfaceHarness('menu')
    // no rail set with no strip
    await shell.read('buttons').should.not.include('Settings')
    await a11yAudit()
    await menu.press('Close')
    await menu.read('exists').should.be.false()
  })

  test('on a desktop the controls are a bar with names', async function () {
    await render(<template><WebDeviceShell /></template>)
    posture.set(POSTURE_INPUTS.desktop)
    await settled()
    const shell = new DeviceShell()
    const camera = new RailActionHarness('camera')
    await shell.read('chrome').should.equal('bar')
    await shell.read('hasShellToolbar').should.be.false()
    // in place
    await shell.read('hasInMain', camera.element).should.be.true()
    await camera.textOf().should.equal('Camera')
    await a11yAudit()
  })
})

module('Example | web-device-shell | the stack, on the closed Duo', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('a row pushes a page, and Back takes the place of the menu button', async function () {
    await render(<template><WebDeviceShell /></template>)
    const shell = new DeviceShell()
    const rail = shell.shellToolbar
    const posts = new ShellStackHarness('posts')
    await shell.openRow('Pilot Coffee')
    await posts.read('titles').should.eql(['Posts', 'Pilot Coffee'])
    await shell.read('heading').should.equal('Pilot Coffee')
    await rail.read('setControlNames').should.eql(['Back to Posts', 'Post', 'Sections', 'Camera'])
    await posts.top.read('backLabel').should.equal('Back to Posts')
    await posts.top.read('hasHeadingFocus').should.be.true()
    await a11yAudit()

    await shell.openRow('Photos')
    await posts.read('titles').should.eql(['Posts', 'Pilot Coffee', 'Photos'])
    await a11yAudit()
    await rail.back()
    await posts.back()
    // at the root, the menu button is back
    await rail.read('setControlNames').should.eql(['Menu', 'Post', 'Sections', 'Camera'])
  })

  test('each section keeps its stack, and the chosen tab again goes to the root', async function () {
    await render(<template><WebDeviceShell /></template>)
    const shell = new DeviceShell()
    const tabs = new RailTabsHarness('sections')
    const posts = new ShellStackHarness('posts')
    await shell.openRow('Cafe Ojo')
    await tabs.select('Cafes')
    await shell.read('heading').should.equal('Cafes')
    await shell.shellToolbar.read('backControl').should.be.null()
    await tabs.select('Posts')
    await shell.read('heading').should.equal('Cafe Ojo')
    await tabs.select('Posts')
    await posts.read('depth').should.equal(0)
    await a11yAudit()
  })

  test('the camera stays rendered, and its rail set has the steps', async function () {
    await render(<template><WebDeviceShell /></template>)
    const shell = new DeviceShell()
    // At rest the modal is no surface for the harness, and its control has the same name. So the
    // test finds the surface only after the press.
    await shell.shellToolbar.press('Camera')
    const camera = new ShellSurfaceHarness('camera')
    await camera.read('isOpen').should.be.true()
    const steps = new RailTabsHarness('steps')
    await steps.select('Talk')
    await steps.read('selected').should.equal('Talk')
    await camera.textOf().should.include('Say how it was.')
    await a11yAudit()
  })
})

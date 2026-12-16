import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  POSTURE_INPUTS,
  RailTabsHarness,
  ShellStackHarness,
  ShellSurfaceHarness,
  setupDevicePosture,
} from '@ember-joinery/test-support'
import WebDeviceShell from 'docs-app/examples/web-device-shell'
import { DeviceShell } from 'docs-app/tests/helpers/harnesses/examples/web-device-shell'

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

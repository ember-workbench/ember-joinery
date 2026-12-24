import { module, test } from 'qunit'
import { visit } from '@ember/test-helpers'
import { setupApplicationTest } from 'ember-qunit'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  InspectorHarness,
  SplitViewHarness,
  StatusBarHarness,
  TitleBarHarness,
  WindowFrameHarness,
} from '@ember-joinery/test-support'
import { hostPlatform, shellFor } from 'ember-electron/platform'

const CLEAR = 'rgba(0, 0, 0, 0)'
const root = document.documentElement

module('Acceptance | the desktop shell', function (hooks) {
  setupApplicationTest(hooks)

  // The Electron preload script sets this object. A test sets it to be a host.
  hooks.afterEach(() => delete window.joineryHost)

  test('in a browser, the window frame has each region and CSS glass', async function (assert) {
    await visit('/')
    const frame = new WindowFrameHarness('window')

    assert.true(frame.isFill, 'the frame fills the viewport')
    assert.true(frame.hasFullHeightSidebar)
    assert.strictEqual(frame.label, 'Notes', 'the title names the window')
    for (const region of ['title-bar', 'sidebar', 'body', 'status-bar']) {
      assert.true(frame.has(region), `it has the ${region}`)
    }
    assert.strictEqual(new TitleBarHarness('main').title, 'Notes')
    assert.strictEqual(new TitleBarHarness('sidebar').controls, 'none', 'no room for controls')
    assert.deepEqual(new SplitViewHarness('notes').columnNames, ['sidebar', 'detail'])
    assert.deepEqual(new StatusBarHarness('status').items, ['3 notes', 'Host: browser'])

    assert.strictEqual(root.dataset.jnMaterial, 'glass')
    const before = getComputedStyle(frame.sidebar, '::before')
    assert.notStrictEqual(before.backgroundColor, CLEAR, 'the sidebar has a CSS fill')
    assert.notStrictEqual(getComputedStyle(frame.element).backgroundColor, CLEAR)

    await a11yAudit()
  })

  test('the sidebar of the split view toggles', async function (assert) {
    await visit('/')
    const view = new SplitViewHarness('notes')

    assert.false(view.isCompact)
    assert.strictEqual(view.visibility, 'all')
    await view.toggleSidebar()
    assert.strictEqual(view.visibility, 'detail-only')
    assert.deepEqual(view.columnNames, ['detail'])
    await view.toggleSidebar()
    assert.deepEqual(view.columnNames, ['sidebar', 'detail'])
  })

  test('the inspector toggles', async function (assert) {
    await visit('/')
    const inspector = new InspectorHarness('details')

    assert.false(inspector.isCompact)
    assert.true(inspector.isOpen)
    assert.strictEqual(inspector.title, 'Details')
    await inspector.toggle()
    assert.false(inspector.isOpen)
    await a11yAudit()
    await inspector.toggle()
    assert.true(inspector.isOpen)
  })

  test('the title bars are drag regions', async function (assert) {
    await visit('/')
    for (const name of ['main', 'sidebar']) {
      const bar = new TitleBarHarness(name)
      assert.true(bar.isDraggable, `${name}: the component marks the drag region`)
      // Not each browser reports the property. Where one does, the value is `drag`.
      const style = getComputedStyle(bar.element)
      const region = style.getPropertyValue('app-region') || style.webkitAppRegion
      if (region) assert.strictEqual(region, 'drag', `${name}: app-region`)
    }
  })

  test('in Electron on macOS, the window draws the material of the sidebar', async function (assert) {
    window.joineryHost = { platform: 'darwin' }
    await visit('/')
    const frame = new WindowFrameHarness('window')

    assert.strictEqual(root.dataset.jnMaterial, 'native')
    assert.strictEqual(new TitleBarHarness('sidebar').controls, 'start', 'room for the controls')
    assert.strictEqual(new TitleBarHarness('main').controls, 'none')
    assert.deepEqual(new StatusBarHarness('status').items, ['3 notes', 'Host: darwin'])

    assert.strictEqual(
      frame.sidebar.getAttribute('data-material-blending'),
      'behind-window',
      'the sidebar is the material that the window draws',
    )
    const before = getComputedStyle(frame.sidebar, '::before')
    assert.strictEqual(before.backgroundColor, CLEAR, 'the sidebar draws no fill')
    assert.strictEqual(before.backdropFilter, 'none', 'the sidebar draws no blur')
    assert.strictEqual(before.boxShadow, 'none', 'the sidebar draws no edge')

    // Each element behind the sidebar is clear, so the window shows through.
    for (const element of [frame.sidebar, frame.element, document.body, root]) {
      assert.strictEqual(getComputedStyle(element).backgroundColor, CLEAR)
    }
    assert.notStrictEqual(getComputedStyle(frame.body).backgroundColor, CLEAR, 'content is opaque')

    await a11yAudit()
  })
})

module('Unit | platform', function () {
  test('the host decides the material and the room for the window controls', function (assert) {
    assert.strictEqual(hostPlatform(undefined), 'browser')
    assert.strictEqual(hostPlatform({ platform: 'darwin' }), 'darwin')
    assert.deepEqual(shellFor('browser'), { material: 'glass', controls: 'none' })
    assert.deepEqual(shellFor('darwin'), { material: 'native', controls: 'start' })
    assert.deepEqual(shellFor('win32'), { material: 'native', controls: 'none' })
    assert.deepEqual(shellFor('linux'), { material: 'glass', controls: 'none' })
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import MacosInspector from 'docs-app/examples/macos-inspector'
import { Shell, phoneFrame } from 'docs-app/tests/helpers/harnesses/examples/macos-inspector'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | macos-inspector', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a document, an inspector with two tabs, and a status bar', async function () {
    await render(
      <template>
        <div style="width: 1100px"><MacosInspector /></div>
      </template>,
    )
    const app = new Shell()
    await app.frame.read('isFill').should.be.true()
    // the window is what it inspects
    await app.read('windowInContent').should.be.true()
    // the title row is over a toolbar row
    await app.bar.read('variant').should.equal('expanded')
    await app.bar.read('controls').should.equal('none')
    await app.bar.read('title').should.equal('Harbour guide')
    // the toggle is at the end of the bar
    await app.read('toggleInBar').should.be.true()
    // the toolbar has its own row
    await app.read('toolbarInBar').should.be.true()
    await app.toolbar
      .read('labels')
      .should.eql([
        'Bold',
        'Italic',
        'Underline',
        'Align start',
        'Align centre',
        'Align end',
        'Insert image',
        'Insert table',
      ])
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    await app.read('isOpen').should.be.true()
    await app.tabs.read('tabValues').should.eql(['format', 'arrange'])
    await app.tabs.read('selected').should.equal('format')
    await app.tabs.textOf('panel').should.include('Font')
    await app.tabs.select('arrange')
    await app.tabs.textOf('panel').should.include('Width')

    await the(app.frame.has('status-bar')).should.be.true()
    // the word count
    await the(/^\d+ words$/.test(app.status.items[0]!)).should.be.true()
    await the(app.status.items[1]).should.equal('100%')
    await app.zoom('Zoom in').click()
    // the zoom control changes the zoom
    await the(app.status.items[1]).should.equal('110%')
    await app.zoom('Zoom out').click()
    await the(app.status.items[1]).should.equal('100%')

    await app.toggle()
    await app.read('isOpen').should.be.false()
    // the toggle closes the inspector
    await app.read('pane').should.be.null()
    await app.toggle()
    await app.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('on a phone: the inspector is a sheet, opened from the title bar', async function () {
    const page = await phoneFrame('macos-inspector')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isCompact)
    // a sheet, closed
    await app.read('isOpen').should.be.false()
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.isTriggerTall)
    // a touch target of 44px
    await the((await app.boxOf('trigger')).height >= 44).should.be.true()

    await app.open()
    await app.sheet.read('isOpen').should.be.true()
    await app.sheet.read('label').should.equal('Inspector')
    await app.tabs.select('arrange')
    await app.tabs.textOf('panel').should.include('Width')
    await app.close()
    await app.read('isOpen').should.be.false()
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the inspector is on the left of the document', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1100px"><MacosInspector /></div>
        </DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const pane = await app.boxOf('pane')
    const content = await app.boxOf('content')
    // the inspector ends where the document starts
    await the(pane.right <= content.left + 1).should.be.true()
    const title = await app.bar.boxOf('titleElement')
    const toggle = await app.boxOf('trigger')
    // the title is on the right of the toggle
    await the(title.left >= toggle.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass" style="width: 1100px"><MacosInspector /></div>
      </template>,
    )
    // the title bar is glass
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    // the inspector is a material
    await new Shell().classesOf('pane').should.include('jn-material')
    await new Shell().attributeOf('pane', 'data-material').should.equal('sidebar')
    await a11yAudit()

    await render(
      <template>
        <div style="width: 1100px"><MacosInspector /></div>
      </template>,
    )
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | macos-inspector | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the inspector trigger goes to the rail of the window, and back without it', async function () {
    await render(
      <template>
        <div style="width: 1100px"><MacosInspector /></div>
      </template>,
    )
    const app = new Shell()
    // the window renders the rail
    await app.frame.read('hasShellToolbar').should.be.true()
    // the inspector does not
    await app.read('hasShellToolbar').should.be.false()
    // the trigger is in the rail
    await new Region(() => app.frame.shellToolbar.element)
      .read('holds', app.trigger)
      .should.be.true()
    await app.frame.shellToolbar.read('controls').should.have.length(1)
    // and not in the title bar
    await app.read('toggleInBar').should.be.false()
    // the format tools are not main actions: they stay in the title bar
    await app.read('toolbarInBar').should.be.true()
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.frame.read('hasShellToolbar').should.be.false()
    // back in the title bar
    await app.read('toggleInBar').should.be.true()
  })
})

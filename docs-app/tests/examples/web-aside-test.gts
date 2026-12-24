import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { EmptyHarness, the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import WebAside from 'docs-app/examples/web-aside'
import { Example } from 'docs-app/components/example'
import { Frame, Shell } from 'docs-app/tests/helpers/harnesses/examples/web-aside'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new Frame().showPhone()
}

module('Example | web-aside', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a sidebar, a page with a table, and an inspector at the end', async function () {
    await render(<template><WebAside /></template>)
    const app = new Shell()
    await app.frame.read('layout').should.equal('alt')
    await app.frame.read('isFullscreen').should.be.true()
    // the Sidebar is in the sidebar region
    await app.read('sidebarInRegion').should.be.true()
    // the page header is the bar
    await app.page.read('isHeaderSticky').should.be.true()
    // the sidebar's trigger is in the page header
    await app.read('triggerInHeader').should.be.true()
    // the inspector's trigger is in the page header
    await app.read('inspectorTriggerInHeader').should.be.true()
    await app.read('mainCount').should.equal(1)
    await app.read('h1Count').should.equal(1)

    await app.read('menuButtonLabels').should.eql(['Orders', 'Suppliers', 'Products', 'Reports'])
    await app.menuButton('Orders').read('isActive').should.be.true()
    await app.menuButton('Orders').attributeOf('element', 'aria-current').should.equal('page')
    await app.page.read('title').should.equal('Orders')
    await app.table.read('columns').should.eql(['Order', 'Supplier', 'Status', 'Placed', 'Total'])
    await app.table.read('rowCount').should.equal(16)

    await app.inspector.read('isCompact').should.be.false()
    await app.inspector.read('isOpen').should.be.true()
    await app.inspector.read('label').should.equal('Order details')
    // the first order, to start
    await app.inspector.read('title').should.equal('PO-3184')
    await app.inspector.textOf('pane').should.include('Marlow Foods')

    await app.order('PO-3181').click()
    // the inspector follows the selection
    await app.inspector.read('title').should.equal('PO-3181')
    await app.inspector.textOf('pane').should.include('Rheinwerk Steel')
    await app.order('PO-3181').attributeOf('element', 'aria-pressed').should.equal('true')

    await app.status.read('value').should.equal('ordered')
    await app.status.select('shipped')
    // the table shows the new status
    await the(app.table.rows[3]![2]).should.equal('Shipped')

    await app.inspector.toggle()
    // the trigger closes the pane
    await app.inspector.read('isOpen').should.be.false()
    await app.order('PO-3179').click()
    // a row opens it again
    await app.inspector.read('isOpen').should.be.true()
    await app.inspector.read('title').should.equal('PO-3179')
    await a11yAudit()

    await app.menuButton('Suppliers').click()
    await app.page.read('title').should.equal('Suppliers')
    await app.page.find(EmptyHarness).read('title').should.equal('No Suppliers yet')
    // the inspector is for the orders only
    await app.inspector.read('pane').should.be.null()
    await a11yAudit()
  })

  test('on a phone: the inspector is a sheet, and the sidebar is a sheet', async function () {
    const page = await phoneFrame('web-aside')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isMobile && app.inspector.isCompact)
    // the inspector is a sheet, closed
    await app.inspector.read('isOpen').should.be.false()
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.inspectorTriggerHeight >= 44)
    const trigger = await app.inspector.boxOf('trigger')
    // a 44px target
    await the(trigger.height >= 44).should.be.true()
    const row = await app.order('PO-3182').boxOf()
    // a 44px target
    await the(row.height >= 44).should.be.true()

    await app.order('PO-3182').click()
    await waitUntil(() => app.inspector.isOpen)
    // a row opens the sheet
    await app.inspector.sheet.read('isOpen').should.be.true()
    await app.inspector.read('title').should.equal('PO-3182')
    await app.inspector.sheet.close()
    await app.inspector.read('isOpen').should.be.false()

    await app.inspector.toggle()
    // the trigger opens the sheet too
    await app.inspector.read('isOpen').should.be.true()
    await app.inspector.sheet.close()

    // the app navigation is a sheet, closed
    await app.read('isOpen').should.be.false()
    await app.toggle()
    await app.read('isOpen').should.be.true()
    await app.menuButton('Reports').click()
    await waitUntil(() => !app.isOpen)
    // a link closes the sheet and shows its screen
    await app.page.read('title').should.equal('Reports')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, and the inspector is on the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebAside /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await waitUntil(() => app.side === 'right')
    const nav = await app.boxOf('container')
    const content = await app.inspector.boxOf('content')
    const pane = await app.inspector.boxOf('pane')
    // the sidebar starts where the content ends
    await the(nav.left >= content.right - 1).should.be.true()
    // the inspector ends where the content starts
    await the(pane.right <= content.left + 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebAside /></div>
      </template>,
    )
    // the page header is glass
    await new Shell().page.styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    // the sidebar is a material
    await new Shell().frame.classesOf('sidebar').should.include('jn-material')
    // the inspector is a material
    await new Shell().inspector.classesOf('pane').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebAside /></template>)
    // no glass without the attribute
    await new Shell().page.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-aside | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the triggers and the main action go to the rail, and come back without it', async function () {
    await render(<template><WebAside /></template>)
    const app = new Shell()
    await app.frame.read('hasShellToolbar').should.be.true()
    const toolbar = app.frame.shellToolbar
    // the sidebar and inspector triggers are in the rail
    await toolbar.read('controlNames').should.have.length(2)
    await toolbar.read('controlNames').should.include('Toggle Sidebar')
    await toolbar.read('controlNames').should.include('Toggle the details')
    // the main action is in the rail
    await toolbar.read('itemNames').should.eql(['New order'])
    // and not in the page header
    await new Region(() => app.page.header).read('buttons').should.eql([])
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.frame.read('hasShellToolbar').should.be.false()
    await app.read('triggerInHeader').should.be.true()
    await app.read('inspectorTriggerInHeader').should.be.true()
    // the main action is back in place
    await app.page.textOf('actions').should.include('New order')
  })
})

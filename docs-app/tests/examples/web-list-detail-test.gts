import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { EmptyHarness, the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import WebListDetail from 'docs-app/examples/web-list-detail'
import { phoneFrame, Shell } from 'docs-app/tests/helpers/harnesses/examples/web-list-detail'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-list-detail', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a sidebar, a list of contacts and the detail of one', async function () {
    await render(<template><WebListDetail /></template>)
    const app = new Shell()
    await app.frame.read('layout').should.equal('alt')
    await app.frame.read('isFullscreen').should.be.true()
    // the Sidebar is in the sidebar region
    await the(app.frame.sidebar.contains(app.container)).should.be.true()
    // the trigger is in the header
    await the(app.frame.header.contains(app.trigger)).should.be.true()
    await app.read('mainCount').should.equal(1)
    await app.read('h1Count').should.equal(1)
    await app.read('title').should.equal('Contacts')

    await app.read('menuButtonLabels').should.eql(['Contacts', 'Companies', 'Deals', 'Tasks'])
    await app.menuButton('Contacts').read('isActive').should.be.true()
    await app.menuButton('Contacts').attributeOf('element', 'aria-current').should.equal('page')

    await app.split.read('isCompact').should.be.false()
    await app.split.read('columnNames').should.eql(['sidebar', 'detail'])
    await app.read('rows').should.have.length(16)
    await app.attributeOf(app.row('Adele Fontaine'), 'aria-current').should.equal('page')
    // the first contact, to start
    await app.page.read('title').should.equal('Adele Fontaine')

    await app.locate(app.row('Dmitri Volkov')).click()
    // the detail follows the list
    await app.page.read('title').should.equal('Dmitri Volkov')
    await app.page.read('description').should.equal('IT Director, Baltic Freight')
    await app.attributeOf(app.row('Dmitri Volkov'), 'aria-current').should.equal('page')
    await app.attributeOf(app.row('Adele Fontaine'), 'aria-current').should.be.null()

    await app.search.fillIn('baltic')
    // the search filters
    await app.read('rowNames').should.eql(['Dmitri Volkov', 'Katya Sorokina'])
    await app.search.clear()

    const before = app.split.widthOf('sidebar')
    await app.split.pressSeparator(0, 'ArrowRight')
    // the arrow keys move the divider
    await the(app.split.widthOf('sidebar') > before).should.be.true()

    await app.split.toggleSidebar()
    // the toggle hides the list
    await app.split.read('columnNames').should.eql(['detail'])
    await app.split.toggleSidebar()
    await app.split.read('columnNames').should.eql(['sidebar', 'detail'])
    await a11yAudit()

    await app.menuButton('Deals').click()
    await app.read('title').should.equal('Deals')
    await app.menuButton('Deals').read('isActive').should.be.true()
    await app.find(EmptyHarness).read('title').should.equal('No Deals yet')
    await a11yAudit()
  })

  test('on a phone: the list, then the detail with a back button, and the sidebar is a sheet', async function () {
    const page = await phoneFrame('web-list-detail')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isMobile && app.split.isCompact)
    // the list is the first screen
    await app.split.read('compactColumn').should.equal('sidebar')
    await app.split.read('backButton').should.be.null()
    // a 44px target
    await the((await app.boxOf(app.row('Carmen Ortega'))).height >= 44).should.be.true()

    await app.locate(app.row('Carmen Ortega')).click()
    // a row shows the detail
    await app.split.read('compactColumn').should.equal('detail')
    await app.page.read('title').should.equal('Carmen Ortega')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.backButtonHeight >= 44)
    // a 44px target
    await the((await app.split.boxOf('backButton')).height >= 44).should.be.true()
    await app.split.back()
    // back returns to the list
    await app.split.read('compactColumn').should.equal('sidebar')

    // the app navigation is a sheet, closed
    await app.read('isOpen').should.be.false()
    await app.toggle()
    await app.sheet.read('isOpen').should.be.true()
    await app.menuButton('Tasks').click()
    await waitUntil(() => !app.isOpen)
    // a link closes the sheet and shows its screen
    await app.read('title').should.equal('Tasks')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, and the list is on the right of the detail', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebListDetail /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await waitUntil(() => app.side === 'right')
    const nav = await app.boxOf('container')
    const list = await app.split.boxOf('sidebar')
    const detail = await app.split.boxOf('detail')
    // the sidebar starts where the list ends
    await the(nav.left >= list.right - 1).should.be.true()
    // the list starts where the detail ends
    await the(list.left >= detail.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebListDetail /></div>
      </template>,
    )
    // the header is glass
    await new Shell().frame.styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    // the sidebar is a material
    await new Shell().frame.classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebListDetail /></template>)
    // no glass without the attribute
    await new Shell().frame.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-list-detail | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  // Open in landscape, the page is 867px wide: the shell shows its columns, and the strip has the rail.
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.openLandscape)

  test('the two toggles and Add contact go to the rail, and come back without it', async function () {
    await render(<template><WebListDetail /></template>)
    const app = new Shell()
    const header = new Region(() => app.frame.header)
    const split = new Region(() => app.split.element)
    await app.frame.read('hasShellToolbar').should.be.true()
    await app.frame.shellToolbar
      .read('controlNames')
      .should.eql(['Toggle Sidebar', 'Toggle the list'])
    await app.frame.shellToolbar.read('itemNames').should.eql(['Add contact'])
    await header.read('buttons').should.not.include('Toggle Sidebar')
    await header.read('buttons').should.not.include('Add contact')
    await split.read('buttons').should.not.include('Toggle the list')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.frame.read('hasShellToolbar').should.be.false()
    await header.read('buttons').should.include('Toggle Sidebar')
    await header.read('buttons').should.include('Add contact')
    await split.read('buttons').should.include('Toggle the list')
  })
})

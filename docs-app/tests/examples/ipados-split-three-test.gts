import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import IpadosSplitThree from 'docs-app/examples/ipados-split-three'
import { Helpdesk, phoneFrame } from 'docs-app/tests/helpers/harnesses/examples/ipados-split-three'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | ipados-split-three', function (hooks) {
  setupRenderingTest(hooks)

  test('the tablet layout: queues, conversations and a conversation', async function () {
    await render(<template><IpadosSplitThree /></template>)
    const view = new Helpdesk()
    await view.read('columnNames').should.eql(['sidebar', 'content', 'detail'])
    await view.tagNameOf('sidebar').should.equal('nav')
    await view.attributeOf('sidebar', 'aria-label').should.equal('Queues')
    await view.attributeOf('content', 'aria-label').should.equal('Conversations')
    await view.tagNameOf('detail').should.equal('main')
    await view
      .read('queues')
      .should.eql(['Inbox', 'Assigned to me', 'Urgent', 'Waiting', 'Solved', 'Spam'])
    await view.read('currentQueue').should.equal('Inbox')
    await view.listBar.read('title').should.equal('Inbox')
    await view.listBar.tagNameOf('titleElement').should.equal('h2')
    await view.read('subjects').should.have.length(10)
    await view.read('currentSubject').should.equal('Checkout fails with a saved card')
    await view.detailBar.read('title').should.equal('Checkout fails with a saved card')
    // the one main heading
    await view.detailBar.tagNameOf('titleElement').should.equal('h1')
    await view.read('messages').should.have.length(7)
    // the messages scroll below the bar
    await view.detailBar.read('isSticky').should.be.true()
    await view.styleOf('detailBody', 'overflow-y').should.equal('auto')

    await view.openTicket('Invoice shows the wrong tax rate')
    await view.read('currentSubject').should.equal('Invoice shows the wrong tax rate')
    await view.detailBar.read('title').should.equal('Invoice shows the wrong tax rate')
    await view.read('messages').should.have.length(4)
    await a11yAudit()

    await view.pickQueue('Urgent')
    await view.read('currentQueue').should.equal('Urgent')
    await view.listBar.read('title').should.equal('Urgent')
    await view
      .read('subjects')
      .should.eql([
        'Checkout fails with a saved card',
        'Team cannot sign in after the domain change',
      ])
    await a11yAudit()

    await view.pickQueue('Spam')
    await view.read('subjects').should.eql([])
    await view.detailBar.read('title').should.equal('No conversation')
    await a11yAudit()
  })

  test('the "Columns" control: the sidebar tiles, overlays or displaces', async function () {
    // The view measures its own width. 1100 pixels is wide, but too narrow for three columns.
    await render(
      <template>
        <div style="width: 1100px"><IpadosSplitThree /></div>
      </template>,
    )
    const view = new Helpdesk()
    await waitUntil(() => view.width === 1100)
    await the(view.detailBar.trailing!.contains(view.modes.element)).should.be.true()
    await view.modes.attributeOf('element', 'aria-label').should.equal('Columns')
    await view.modes.read('itemValues').should.eql(['tile', 'overlay', 'displace'])
    await view.modes.read('value').should.eql(['tile'])
    await view.read('sidebarLayout').should.equal('tiled')

    await view.modes.toggle('overlay')
    await view.read('mode').should.equal('overlay')
    // the view is too narrow for three columns
    await view.read('sidebarLayout').should.equal('overlaid')
    await view.attributeOf('sidebar', 'data-floating').should.not.be.null()
    await view.locate('backdrop').should.not.be.absent()
    await a11yAudit()
    await view.pressBackdrop()
    await view.read('visibility').should.equal('double-column')
    await view.read('columnNames').should.eql(['content', 'detail'])
    // the toggle is in the list
    await the(view.listBar.leading!.contains(view.sidebarToggle)).should.be.true()
    await view.toggleSidebar()
    await view.read('sidebarLayout').should.equal('overlaid')
    await view.pressBackdrop()

    await view.modes.toggle('displace')
    await view.toggleSidebar()
    await view.read('sidebarLayout').should.equal('displaced')
    await view.read('columnNames').should.eql(['sidebar', 'content', 'detail'])
    const detail = await view.boxOf('detail')
    // it goes off the edge
    await the(detail.right > (await view.boxOf()).right).should.be.true()
    await a11yAudit()

    await view.modes.toggle('tile')
    await view.read('sidebarLayout').should.equal('tiled')
    await a11yAudit()
  })

  test('on a phone: a stack of three screens, with a back button', async function () {
    const page = await phoneFrame('ipados-split-three')
    const view = new Helpdesk({ within: page })
    await waitUntil(() => view.isCompact)
    // the queues first
    await view.read('compactColumn').should.equal('sidebar')
    // the modes are for a wide view
    await view.modes.read('exists').should.be.false()

    await view.pickQueue('Assigned to me')
    await view.read('compactColumn').should.equal('content')
    await view.listBar.read('title').should.equal('Assigned to me')
    await the(
      (await view.boxOf(view.ticketLink('Add a second workspace'))).height >= 44,
    ).should.be.true()

    await view.openTicket('Add a second workspace')
    await view.read('compactColumn').should.equal('detail')
    await view.detailBar.read('title').should.equal('Add a second workspace')
    const back = view.backButtonIn('detail')
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => view.heightOf(back.element) >= 44)
    // a touch target
    await the((await back.boxOf()).width >= 44).should.be.true()

    await back.click()
    // back to the list
    await view.read('compactColumn').should.equal('content')
    await view.backButtonIn('content').click()
    // back to the queues
    await view.read('compactColumn').should.equal('sidebar')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, then the list, then the detail', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IpadosSplitThree /></DirectionProvider>
      </template>,
    )
    const view = new Helpdesk()
    const sidebar = await view.boxOf('sidebar')
    const list = await view.boxOf('content')
    const detail = await view.boxOf('detail')
    // the sidebar starts where the list ends
    await the(sidebar.left >= list.right - 2).should.be.true()
    // the list starts where the detail ends
    await the(list.left >= detail.right - 2).should.be.true()
    await a11yAudit()
  })

  test('glass: the sidebar and the bars are materials', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IpadosSplitThree /></div>
      </template>,
    )
    const view = new Helpdesk()
    for (const material of [view.sidebar, view.listBar.element, view.detailBar.element]) {
      await view.styleOf(material, 'backdrop-filter', '::before').should.include('blur')
    }
    view.dropGlass()
    // opaque
    await view.styleOf('sidebar', 'content', '::before').should.equal('none')
    await view.detailBar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ipados-split-three | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the sidebar toggle is in the rail, and in the list bar without it', async function () {
    // 1100 pixels is too narrow for three columns, so the view has a sidebar toggle.
    await render(
      <template>
        <div style="width: 1100px"><IpadosSplitThree /></div>
      </template>,
    )
    const view = new Helpdesk()
    const leading = new Region(() => view.listBar.leading)
    await waitUntil(() => view.width === 1100)
    await view.read('hasShellToolbar').should.be.true()
    await view.shellToolbar.read('controls').should.have.length(1)
    await new Region(() => view.shellToolbar.controls[0]!)
      .read('holds', view.sidebarToggle)
      .should.be.true()
    await leading.read('holds', view.sidebarToggle).should.be.false()
    // the "Columns" control stays in the bar
    await new Region(() => view.detailBar.trailing)
      .read('holds', view.modes.element)
      .should.be.true()
    // the toggle in the rail works
    await view.modes.toggle('overlay')
    await view.pressBackdrop()
    await view.read('visibility').should.equal('double-column')
    await view.toggleSidebar()
    await view.read('sidebarLayout').should.equal('overlaid')
    await view.pressBackdrop()
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await view.read('hasShellToolbar').should.be.false()
    await leading.read('holds', view.sidebarToggle).should.be.true()
    await a11yAudit()
  })
})

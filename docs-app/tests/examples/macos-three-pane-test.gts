import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import MacosThreePane from 'docs-app/examples/macos-three-pane'
import { Shell, phoneFrame } from 'docs-app/tests/helpers/harnesses/examples/macos-three-pane'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | macos-three-pane', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: mailboxes, messages and a message, below one title bar', async function () {
    await render(
      <template>
        <div style="width: 1200px"><MacosThreePane /></div>
      </template>,
    )
    const app = new Shell()
    await app.read('isFill').should.be.true()
    // the title bar is across the window
    await the(app.titleBar.contains(app.bar.element)).should.be.true()
    await app.view.read('columnNames').should.eql(['sidebar', 'content', 'detail'])
    // the columns are resizable
    await app.view.read('separators').should.have.length(2)
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    await app.read('linkTexts').should.eql(['Inbox', 'Flagged', 'Drafts', 'Sent', 'Archive', 'Bin'])
    await app.attributeOf(app.link('Inbox'), 'aria-current').should.equal('page')
    // the actions are in the centre
    await the(app.bar.center!.contains(app.toolbar.element)).should.be.true()
    await app.toolbar.read('labels').should.eql(['New message', 'Reply', 'Archive', 'Delete'])
    await app.search.read('label').should.equal('Search messages')

    await app.read('options').should.have.length(12)
    await app.read('selected').should.equal('Harbour schedule for week 24')
    await app.read('subject').should.equal('Harbour schedule for week 24')

    await app.focusList()
    await app.pressInList('ArrowDown')
    // the down arrow selects the next message
    await app.read('selected').should.equal('Invoice 2041 is due')
    // the detail follows the selection
    await app.read('subject').should.equal('Invoice 2041 is due')
    await app.read('activeDescendant').should.equal(app.selectedOption!.id)
    await app.pressInList('ArrowUp')
    await app.read('selected').should.equal('Harbour schedule for week 24')
    await app.pressInList('End')
    await app.attributeOf(app.options.at(-1)!, 'aria-selected').should.equal('true')

    await app.search.fillIn('invoice')
    // the search field filters the messages
    await app.read('options').should.have.length(1)
    await app.search.fillIn('')

    await app.pick(1)
    await app.tool('Archive').click()
    // Archive takes the message from the mailbox
    await app.read('options').should.have.length(11)
    await app.openMailbox('Archive')
    await app.bar.read('title').should.equal('Archive')
    await the(
      app.optionTexts.some(option => option.includes('Invoice 2041 is due')),
    ).should.be.true()

    await app.sidebarButton.click()
    await app.view.read('visibility').should.equal('double-column')
    await app.view.read('columnNames').should.eql(['content', 'detail'])
    await app.sidebarButton.attributeOf('element', 'aria-expanded').should.equal('false')
    await a11yAudit()
  })

  test('on a phone: a column at a time, from the mailboxes to a message and back', async function () {
    const page = await phoneFrame('macos-three-pane')
    const app = new Shell({ within: page })
    await waitUntil(() => app.view.isCompact)
    await app.view.read('columnNames').should.eql(['sidebar'])
    // a touch target of 44px
    await the((await app.boxOf(app.link('Sent'))).height >= 44).should.be.true()

    await app.openMailbox('Sent')
    // a mailbox shows its messages
    await app.view.read('columnNames').should.eql(['content'])
    await app.bar.read('title').should.equal('Sent')
    const second = app.subjects[1]!
    await app.pick(1)
    // a message shows its text
    await app.view.read('columnNames').should.eql(['detail'])
    await app.read('subject').should.equal(second)
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.backHeight >= 44)
    // a touch target of 44px
    await the((await app.back.boxOf()).height >= 44).should.be.true()

    await app.back.click()
    await app.view.read('compactColumn').should.equal('content')
    await app.back.click()
    await app.view.read('compactColumn').should.equal('sidebar')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the mailboxes are on the right of the message', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1200px"><MacosThreePane /></div>
        </DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = await app.view.boxOf('sidebar')
    const list = await app.view.boxOf('content')
    const content = await app.view.boxOf('detail')
    // the mailboxes start where the messages end
    await the(nav.left >= list.right - 1).should.be.true()
    // the messages start where the message ends
    await the(list.left >= content.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass" style="width: 1200px"><MacosThreePane /></div>
      </template>,
    )
    // the title bar is glass
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    // the sidebar is a material
    await new Shell().view.classesOf('sidebar').should.include('jn-material')
    // for native vibrancy
    await new Shell().view
      .attributeOf('sidebar', 'data-material-blending')
      .should.equal('behind-window')
    await a11yAudit()

    await render(
      <template>
        <div style="width: 1200px"><MacosThreePane /></div>
      </template>,
    )
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | macos-three-pane | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the sidebar button and the message toolbar go to the rail, and back without it', async function () {
    await render(<template><MacosThreePane /></template>)
    const app = new Shell()
    const bar = new Region(() => app.bar.element)
    // the window renders the rail
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('controlNames').should.eql(['Toggle sidebar'])
    // the toolbar, whole
    await app.shellToolbar.read('itemNames').should.eql(['Message'])
    await new Region(() => app.shellToolbar.element)
      .read('holds', app.toolbar.element)
      .should.be.true()
    await app.toolbar.read('orientation').should.equal('vertical')
    await bar.read('hasLabel', 'Toggle sidebar').should.be.false()
    await bar.read('hasLabel', 'Reply').should.be.false()
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    // back in the title bar
    await new Region(() => app.bar.leading).read('hasLabel', 'Toggle sidebar').should.be.true()
    // the toolbar is back
    await new Region(() => app.bar.center).read('holds', app.toolbar.element).should.be.true()
    await app.toolbar.read('orientation').should.equal('horizontal')
  })
})

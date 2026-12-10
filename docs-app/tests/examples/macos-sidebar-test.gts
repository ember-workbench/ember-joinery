import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import MacosSidebar from 'docs-app/examples/macos-sidebar'
import { Shell, phoneFrame } from 'docs-app/tests/helpers/harnesses/examples/macos-sidebar'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | macos-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a full-height source list, a title bar and the notes of a folder', async function () {
    await render(
      <template>
        <div style="width: 1100px"><MacosSidebar /></div>
      </template>,
    )
    const app = new Shell()
    // the window is the viewport
    await app.read('isFill').should.be.true()
    await app.view.read('columnNames').should.eql(['sidebar', 'detail'])
    await app.view.tagNameOf('sidebar').should.equal('nav')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)
    await app.bar.read('controls').should.equal('none')

    await app.read('groupLabels').should.eql(['Library', 'Folders'])
    await app
      .read('linkNames')
      .should.eql([
        'All notes',
        'Favourites',
        'Recently deleted',
        'Work',
        'Meetings',
        'Projects',
        'Personal',
        'Recipes',
        'Travel',
      ])
    await app.attributeOf(app.link('All notes'), 'aria-current').should.equal('page')
    await app.bar.read('title').should.equal('All notes')
    await app.read('notes').should.have.length(14)

    await app.openFolder('Meetings')
    await app.bar.read('title').should.equal('Meetings')
    await app.attributeOf(app.link('Meetings'), 'aria-current').should.equal('page')
    await app.attributeOf(app.link('All notes'), 'aria-current').should.be.null()
    await app.read('notes').should.eql(['Weekly planning', 'Design review', 'Budget call'])

    await app.action('New note').click()
    // the action adds a note to the folder
    await the(app.notes[0]).should.equal('Untitled note')

    await app.filter.fillIn('tra')
    // the field filters the list
    await app.read('linkNames').should.eql(['Personal', 'Travel'])
    await app.filter.fillIn('')

    // the toggle is in the title bar
    await app.read('toggleIsInBar').should.be.true()
    await app.view.toggleSidebar()
    await app.view.read('columnNames').should.eql(['detail'])
    await app.view.toggleSidebar()
    await app.view.read('columnNames').should.eql(['sidebar', 'detail'])
    await a11yAudit()
  })

  test('on a phone: the source list is the first screen, and Back returns to it', async function () {
    const page = await phoneFrame('macos-sidebar')
    const app = new Shell({ within: page })
    await waitUntil(() => app.view.isCompact)
    // one column at a time
    await app.view.read('columnNames').should.eql(['sidebar'])
    // a touch target of 44px
    await the((await app.boxOf(app.link('Meetings'))).height >= 44).should.be.true()

    await app.openFolder('Meetings')
    // a link shows its folder
    await app.view.read('columnNames').should.eql(['detail'])
    await app.bar.read('title').should.equal('Meetings')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.backButtonHeight >= 44)
    // a touch target of 44px
    await the((await app.view.boxOf('backButton')).height >= 44).should.be.true()

    await app.view.back()
    await app.view.read('columnNames').should.eql(['sidebar'])
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the source list is on the right of the content', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1100px"><MacosSidebar /></div>
        </DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = await app.view.boxOf('sidebar')
    const content = await app.view.boxOf('detail')
    // the sidebar starts where the content ends
    await the(nav.left >= content.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass" style="width: 1100px"><MacosSidebar /></div>
      </template>,
    )
    // the title bar blurs what scrolls under it
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.match(/blur/)
    // the sidebar is a material
    await new Shell().view.classesOf('sidebar').should.include('jn-material')
    // for native vibrancy
    await new Shell().view
      .attributeOf('sidebar', 'data-material-blending')
      .should.equal('behind-window')
    await a11yAudit()

    await render(
      <template>
        <div style="width: 1100px"><MacosSidebar /></div>
      </template>,
    )
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | macos-sidebar | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the sidebar toggle and the note actions go to the rail, and back without it', async function () {
    await render(<template><MacosSidebar /></template>)
    const app = new Shell()
    const bar = new Region(() => app.bar.element)
    // the window renders the rail
    await app.read('hasShellToolbar').should.be.true()
    // the sidebar toggle
    await app.shellToolbar.read('controls').should.have.length(1)
    await app.read('toggleIsInRail').should.be.true()
    await app.shellToolbar.read('itemNames').should.eql(['New note', 'Share'])
    await bar.read('hasLabel', 'New note').should.be.false()
    await bar.read('hasLabel', 'Share').should.be.false()
    // the toggle is not in the split view
    await app.view.read('sidebarToggle').should.be.null()
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    // the toggle is back in the title bar
    await app.read('toggleIsInBar').should.be.true()
    const trailing = new Region(() => app.bar.trailing)
    await trailing.read('hasLabel', 'New note').should.be.true()
    await trailing.read('hasLabel', 'Share').should.be.true()
  })
})

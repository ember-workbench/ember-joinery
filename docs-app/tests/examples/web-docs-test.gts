import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import WebDocs from 'docs-app/examples/web-docs'
import { phoneFrame, Docs } from 'docs-app/tests/helpers/harnesses/examples/web-docs'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-docs', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a header, the section tree, the article and its contents', async function () {
    await render(<template><WebDocs /></template>)
    const shell = new Docs()
    await shell.styleOf('header', 'position').should.equal('sticky')
    await shell.attributeOf('sidebar', 'aria-label').should.equal('Documentation')
    await shell.styleOf('sidebar', 'position').should.equal('sticky')
    await the(shell.groups.map(group => group.label)).should.eql([
      'Get started',
      'Guides',
      'Reference',
    ])
    await the(shell.treeLinks.slice(0, 3)).should.eql([
      'Introduction',
      'Installation',
      'Quick start',
    ])
    await shell.read('current').should.equal('Introduction')
    await shell.read('title').should.equal('Introduction')

    await shell.tagNameOf('aside').should.equal('nav')
    await shell.attributeOf('aside', 'aria-label').should.equal('On this page')
    const headings = shell.headings
    // a link for each heading
    await shell.read('contents').should.eql(headings)
    // the first heading is current
    await shell.read('currentHeading').should.equal(headings[0]!)
    await shell.pick(headings[2]!, shell.aside)
    await shell.read('currentHeading').should.equal(headings[2]!)

    await shell.groups[2]!.close()
    // the group collapses
    await the(shell.treeLinks.includes('Configuration')).should.be.false()

    await shell.pick('Installation')
    await shell.read('title').should.equal('Installation')
    await shell.read('current').should.equal('Installation')
    await shell.read('pagerTexts').should.eql(['Previous Introduction', 'Next Quick start'])
    await shell.locate(shell.pager[1]!).click()
    await shell.read('title').should.equal('Quick start')
    await a11yAudit()
  })

  test('the search opens a command menu, and the version is a select', async function () {
    await render(<template><WebDocs /></template>)
    const shell = new Docs()
    await shell.search.read('isOpen').should.be.false()
    await shell.button('search').click()
    await shell.search.read('isOpen').should.be.true()
    await shell.search.command.read('headings').should.eql(['Get started', 'Guides', 'Reference'])
    await a11yAudit()
    await shell.search.command.search('them')
    await shell.search.command.choose('Theming')
    await shell.search.read('isOpen').should.be.false()
    await shell.read('title').should.equal('Theming')

    await shell.version.read('label').should.equal('Version')
    await shell.version.read('valueText').should.equal('v3.2')
    await shell.version.open()
    await shell.version.select('v3.1')
    await shell.version.read('valueText').should.equal('v3.1')
    await a11yAudit()
  })

  test('on a phone: a menu button opens the section tree in a sheet', async function () {
    const shell = new Docs({ within: await phoneFrame('web-docs') })
    // no sidebar
    await shell.styleOf('sidebar', 'display').should.equal('none')
    // no table of contents
    await shell.styleOf('aside', 'display').should.equal('none')
    await shell.drawer.read('isOpen').should.be.false()
    // a touch target
    await the((await shell.drawer.boxOf('trigger')).height >= 44).should.be.true()

    await shell.drawer.open()
    await shell.drawer.read('isOpen').should.be.true()
    const tree = shell.drawerTree
    // the same tree
    await the(shell.links(tree).length >= 8).should.be.true()
    await shell.pick('Theming', tree)
    // a link closes the sheet
    await shell.drawer.read('isOpen').should.be.false()
    await shell.read('title').should.equal('Theming')

    await shell.drawer.open()
    await shell.drawer.close()
    await shell.drawer.read('isOpen').should.be.false()
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the section tree is on the right of the article', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebDocs /></DirectionProvider>
      </template>,
    )
    const shell = new Docs()
    const main = await shell.boxOf('main')
    await the((await shell.boxOf('sidebar')).left >= main.right - 1).should.be.true()
    await the((await shell.boxOf('aside')).right <= main.left + 1).should.be.true()
    await a11yAudit()
  })

  test('glass: the header and the sidebar are materials', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebDocs /></div>
      </template>,
    )
    const shell = new Docs()
    for (const bar of [shell.header, shell.sidebar]) {
      await shell.styleOf(bar, 'backdrop-filter', '::before').should.include('blur')
    }
    shell.dropMaterial()
    // opaque
    await shell.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-docs | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the menu button goes to the rail, and comes back without it', async function () {
    await render(<template><WebDocs /></template>)
    const app = new Docs()
    const header = new Region(() => app.header)
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('controlNames').should.eql(['Open the navigation'])
    // the docs have no main actions
    await app.shellToolbar.read('items').should.eql([])
    await header.read('buttons').should.not.include('Open the navigation')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await header.read('buttons').should.include('Open the navigation')
  })
})

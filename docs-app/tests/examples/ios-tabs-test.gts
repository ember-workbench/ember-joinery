import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  InputHarness,
  the,
  POSTURE_INPUTS,
  setupDevicePosture,
} from '@ember-joinery/test-support'
import IosTabs from 'docs-app/examples/ios-tabs'
import { Example } from 'docs-app/components/example'
import { Shell, Frame } from 'docs-app/tests/helpers/harnesses/examples/ios-tabs'

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new Frame().showPhone()
}

module('Example | ios-tabs', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column, four tabs with a stack each, and a search', async function () {
    await render(<template><IosTabs /></template>)
    const app = new Shell()
    // only the content scrolls
    await app.read('isFullscreen').should.be.true()
    // a column of 30rem at most
    await app.styleOf('element', 'max-width').should.equal('480px')
    const marginLeft = await app.styleOf('element', 'margin-left')
    // in the centre
    await app.styleOf('element', 'margin-right').should.equal(marginLeft)
    // with a border at each side
    await app.styleOf('element', 'border-left-width').should.equal('1px')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    // the tab bar is in the footer
    await app.read('tabsInFooter').should.be.true()
    // the capsule is the material
    await app.classesOf('footer').should.not.include('jn-material')
    await app.tabs.read('variant').should.equal('floating')
    await app.tabs.read('labels').should.eql(['Listen', 'Browse', 'Radio', 'Library'])
    await app.tabs.read('current').should.equal('Listen')
    await app.tabs.attributeOf('search', 'aria-label').should.equal('Search')
    await app.tabs.textOf('accessory').should.include('Low Tide')
    await app.bar.read('title').should.equal('Listen')
    await app.bar.read('largeTitle').should.equal('Listen')

    await app.row('Morning Mix').click()
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Morning Mix')
    await app.stack.read('backLabel').should.equal('Listen')

    await app.tabs.select('Library')
    await app.tabs.read('current').should.equal('Library')
    // each tab has its own stack
    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Library')

    await app.tabs.select('Listen')
    // a tab keeps its screen
    await app.bar.read('title').should.equal('Morning Mix')
    await app.tabs.select('Listen')
    // the current tab goes back to its first screen
    await app.stack.read('depth').should.equal(0)

    await app.openSearch()
    await app.tabs.read('current').should.be.null()
    await app.tabs.attributeOf('search', 'aria-current').should.equal('page')
    await app.bar.read('title').should.equal('Search')
    const search = app.find(InputHarness)
    await search.read('label').should.equal('Search music')
    await search.fillIn('tide')
    await the(app.rows.map(row => row.title)).should.eql(['Low Tide', 'Tidewater FM'])
    await a11yAudit()
  })

  test('a scroll down makes the tab bar small, and the mini player plays and stops', async function () {
    await render(<template><IosTabs /></template>)
    const app = new Shell()
    // A short window, so the list scrolls at each size of the test's browser.
    app.resize('400px')
    await app.tabs.read('isMinimized').should.be.false()
    await app.scrollMainTo(40)
    await app.scrollMainTo(300)
    await waitUntil(() => app.tabs.isMinimized)
    await app.tabs.read('isMinimized').should.be.true()

    const player = new ButtonHarness({ within: app.tabs.accessory! })
    await player.read('label').should.equal('Pause')
    await player.click()
    await player.read('label').should.equal('Play')
    await a11yAudit()
  })

  test('on a phone: the tab bar changes the screen, a row pushes a screen and Back returns', async function () {
    const page = await phoneFrame('ios-tabs')
    const app = new Shell({ within: page })
    const box = await app.boxOf()
    // the full width
    await the(box.width).should.equal(375)
    // no border
    await app.styleOf('element', 'border-left-width').should.equal('0px')
    for (const item of [...app.tabs.items, app.tabs.search!]) {
      const { width, height } = await app.tabs.boxOf(item)
      // a tab is a 44px target
      await the(width >= 44 && height >= 44).should.be.true()
    }
    const bar = await app.tabs.boxOf(app.tabs.part('surface'))
    const content = await app.boxOf('main')
    // the content scrolls under the tab bar
    await the(bar.top < content.bottom).should.be.true()

    await app.tabs.select('Radio')
    await app.tabs.read('current').should.equal('Radio')
    await app.bar.read('title').should.equal('Radio')

    await app.row('Tidewater FM').click()
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Tidewater FM')
    const backButton = await app.stack.boxOf('backButton')
    // Back is 44px
    await the(backButton.height >= 44).should.be.true()

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Radio')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the first tab is at the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosTabs /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const first = await app.tabs.boxOf(app.tabs.item('Listen'))
    const last = await app.tabs.boxOf(app.tabs.item('Library'))
    const search = await app.tabs.boxOf('search')
    // the first tab is on the right of the last
    await the(first.left >= last.right).should.be.true()
    // and the search is on the left of the tabs
    await the(search.right <= last.left).should.be.true()

    await app.row('Morning Mix').click()
    const back = await app.stack.boxOf('backButton')
    const title = await app.bar.boxOf('titleElement')
    // Back is on the right of the title
    await the(back.left >= title.right).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IosTabs /></div>
      </template>,
    )
    const bar = (property: string) => {
      const tabs = new Shell().tabs
      return tabs.styleOf(tabs.part('surface'), property, '::before')
    }
    // the tab bar blurs what scrolls under it
    await bar('backdrop-filter').should.include('blur')
    await a11yAudit()

    await render(<template><IosTabs /></template>)
    // no glass without the attribute
    await bar('content').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ios-tabs | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the rail shows, and the tab bar stays at the bottom', async function () {
    await render(<template><IosTabs /></template>)
    const app = new Shell()
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('controls').should.eql([])
    await app.shellToolbar.read('items').should.eql([])
    await app.read('tabsInFooter').should.be.true()
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
  })
})

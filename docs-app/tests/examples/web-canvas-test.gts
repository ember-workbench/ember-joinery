import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import WebCanvas from 'docs-app/examples/web-canvas'
import { phoneFrame, Canvas } from 'docs-app/tests/helpers/harnesses/examples/web-canvas'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-canvas', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a board under a compact header, with floating controls', async function () {
    await render(<template><WebCanvas /></template>)
    const shell = new Canvas()
    await shell.read('isFullscreen').should.be.true()
    await shell.textOf('heading').should.equal('Q3 launch board')
    // a compact header
    await shell.styleOf('header', 'height').should.equal('48px')
    // it has no navigation
    await the(shell.has('sidebar')).should.be.false()

    await shell.attributeOf('board', 'aria-label').should.equal('Board')
    await shell.attributeOf('board', 'tabindex').should.equal('0')
    await shell.styleOf('board', 'overflow-x').should.equal('auto')
    await shell.read('columnNames').should.eql(['Backlog', 'In progress', 'In review', 'Done'])
    // the cards overflow the board
    await shell.read('boardScrollsDown').should.be.true()

    await shell.tools.read('orientation').should.equal('vertical')
    await shell.tools.read('label').should.equal('Tools')
    await shell.tools.read('labels').should.eql(['Select', 'Pan', 'Add card', 'Comment', 'Filter'])
    await shell.tools.classesOf().should.include('jn-material')
    await shell.tools.attributeOf('element', 'data-material').should.equal('popover')
    await shell.tools.focus()
    await shell.tools.press('ArrowDown')
    await shell.tools.read('focusedLabel').should.equal('Pan')
    await shell.locate(shell.tools.focused!).click()
    // the tool is picked
    await shell.tools.attributeOf('focused', 'aria-pressed').should.equal('true')

    await shell.textOf('zoom').should.include('100%')
    await shell.button('zoom-in').click()
    await shell.textOf('zoom').should.include('110%')

    await shell.button('share').click()
    await shell.button('share').read('text').should.equal('Link copied')
    await a11yAudit()
  })

  test('a card moves to another column from its "Move to" menu', async function () {
    await render(<template><WebCanvas /></template>)
    const shell = new Canvas()
    const title = shell.cards('Backlog')[0]!
    const menu = shell.moveMenu(title)
    await menu.open()
    // the other columns
    await menu.read('items').should.eql(['In progress', 'In review', 'Done'])
    await a11yAudit()
    await menu.select('In review')
    await the(shell.cards('Backlog').includes(title)).should.be.false()
    // at the end of its new column
    await the(shell.cards('In review').at(-1)).should.equal(title)
    await a11yAudit()
  })

  test('on a phone: the columns snap, and the toolbar is a bar at the bottom', async function () {
    const page = await phoneFrame('web-canvas')
    const shell = new Canvas({ within: page })
    await waitUntil(() => shell.tools.orientation === 'horizontal')
    const bar = await shell.tools.boxOf()
    // a horizontal bar
    await the(bar.width > bar.height).should.be.true()
    // above the bottom of the screen
    await the(bar.bottom > 700 && bar.bottom <= 800).should.be.true()
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => shell.firstToolHeight >= 44)
    // a touch target
    await the((await shell.tools.boxOf(shell.tools.controls[0]!)).height >= 44).should.be.true()
    await shell.styleOf('board', 'scroll-snap-type').should.match(/^x/)
    await shell.styleOf(shell.columns[0]!, 'scroll-snap-align').should.equal('start')
    // the columns scroll sideways
    await shell.read('boardScrollsSideways').should.be.true()
    // The arrow keys are not tested here. In a frame, the roving focus of the primitives reads
    // the focus of the page's document, not of the frame's, so the keys do not move focus.
    // The desktop test covers the keys.
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the toolbar is on the right of the board', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebCanvas /></DirectionProvider>
      </template>,
    )
    const shell = new Canvas()
    const board = await shell.boxOf('board')
    const tools = await shell.tools.boxOf()
    await the(tools.left > board.left + board.width / 2).should.be.true()
    await the((await shell.boxOf('zoom')).right < board.left + board.width / 2).should.be.true()
    await a11yAudit()
  })

  test('glass: the header, the toolbar and the zoom control are materials', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebCanvas /></div>
      </template>,
    )
    const shell = new Canvas()
    for (const bar of [shell.header, shell.tools.element, shell.zoom]) {
      await shell.styleOf(bar, 'backdrop-filter', '::before').should.match(/blur/)
    }
    shell.removeGlass()
    // opaque
    await shell.tools.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-canvas | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the Share action goes to the rail, and comes back without it', async function () {
    await render(<template><WebCanvas /></template>)
    const app = new Canvas()
    const header = new Region(() => app.header)
    await app.read('hasShellToolbar').should.be.true()
    // the app has no controls for the rail
    await app.shellToolbar.read('controls').should.eql([])
    // the main action is in the rail
    await app.shellToolbar.read('itemNames').should.eql(['Share'])
    // and not in the header
    await header.read('buttons').should.eql([])
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    // the main action is back in the header
    await header.read('buttons').should.eql(['Share'])
  })
})

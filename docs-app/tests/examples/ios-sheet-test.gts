import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import IosSheet from 'docs-app/examples/ios-sheet'
import { Shell, phoneFrame } from 'docs-app/tests/helpers/harnesses/examples/ios-sheet'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | ios-sheet', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column, and a sheet that leaves the map usable', async function () {
    await render(<template><IosSheet /></template>)
    const app = new Shell()
    // only the content scrolls
    await app.read('isFullscreen').should.be.true()
    // a column of 30rem at most
    await app.styleOf('element', 'max-width').should.equal('480px')
    // in the centre
    await app
      .styleOf('element', 'margin-left')
      .should.equal(await app.styleOf('element', 'margin-right'))
    // with a border at each side
    await app.styleOf('element', 'border-left-width').should.equal('1px')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)
    await app.bar.read('title').should.equal('Nearby')
    // ten pins
    await app.read('pins').should.have.length(10)
    await app.sheet.textOf('trigger').should.equal('Show places')
    await app.sheet.read('isOpen').should.be.false()
    await a11yAudit()

    await app.sheet.open()
    await app.sheet.afterOpening()
    await app.sheet.read('isOpen').should.be.true()
    // the page behind it stays in use
    await app.sheet.read('isModal').should.be.false()
    // with no overlay
    await app.sheet.read('overlay').should.be.null()
    await app.sheet.read('side').should.equal('bottom')
    await app.sheet.read('label').should.equal('Places nearby')
    // a handle to drag
    await app.sheet.locate('handle').should.not.be.absent()
    // it opens at the medium detent
    await app.sheet.read('activeSnapPoint').should.equal('0.5')
    await app.sheet.classesOf('content').should.include('jn-material')
    await app.sheet.attributeOf('content', 'data-material').should.equal('sheet')
    // as wide as the column
    await app.sheet.styleOf('content', 'max-width').should.equal('480px')
    await app.read('rows').should.have.length(10)

    await app.pin('Cinder Coffee').click()
    // a press on the map leaves the sheet open
    await app.sheet.read('isOpen').should.be.true()
    await app.pin('Cinder Coffee').read('isPressed').should.be.true()
    await app.read('selected').should.match(/^Cinder Coffee/)
    const row = app.rows.find(candidate => candidate.title === 'Cinder Coffee')!
    // the sheet shows the same place
    await row.attributeOf('element', 'aria-pressed').should.equal('true')

    await app.rows.find(candidate => candidate.title === 'Lantern Books')!.click()
    // and a row selects its pin
    await app.pin('Lantern Books').read('isPressed').should.be.true()
    await a11yAudit()

    await app.inSheet('Make the sheet larger').click()
    await waitUntil(() => app.sheet.activeSnapPoint === '1')
    // the large detent
    await the(Boolean(app.inSheet('Make the sheet smaller'))).should.be.true()
    await app.inSheet('Close').click()
    await waitUntil(() => !app.sheet.isOpen)
    await app.sheet.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the second button opens a cover of the full screen', async function () {
    await render(<template><IosSheet /></template>)
    const app = new Shell()
    await app.cover.attributeOf('trigger', 'aria-label').should.equal('Add a place')
    await app.cover.open()
    await app.cover.read('isOpen').should.be.true()
    await app.cover.read('isModal').should.be.true()
    await app.cover.read('side').should.equal('bottom')
    await app.cover.read('label').should.equal('New place')
    // as high as the window
    await app.cover.styleOf('content', 'height').should.equal(`${app.viewHeight}px`)
    await a11yAudit()

    await app.inCover('Cancel').click()
    await waitUntil(() => !app.cover.isOpen)
    await app.cover.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('on a phone: the sheet rests near half of the screen, then at all of it', async function () {
    const page = await phoneFrame('ios-sheet')
    const app = new Shell({ within: page })
    // the full width
    await the((await app.boxOf()).width).should.equal(375)
    // no border
    await app.styleOf('element', 'border-left-width').should.equal('0px')
    // a 44px target
    await the((await app.sheet.boxOf('trigger')).height >= 44).should.be.true()
    // a 44px target
    await the((await app.cover.boxOf('trigger')).height >= 44).should.be.true()
    // a pin too
    await the((await app.pin('Cinder Coffee').boxOf()).height >= 44).should.be.true()

    await app.sheet.open()
    await app.sheet.afterOpening()
    // the sheet has the full width
    await the((await app.sheet.boxOf('content')).width).should.equal(375)
    await app.sheet.read('activeSnapPoint').should.equal('0.5')
    const height = app.viewHeight
    const medium = () => app.sheetTop > height * 0.4 && app.sheetTop < height * 0.6
    await waitUntil(medium, { timeout: 3000 }).catch(() => {})
    // `the medium detent: the sheet starts near half of ${height}px, at ${app.sheetTop}px`
    await the(medium()).should.be.true()

    await app.pin('Cinder Coffee').click()
    // the map stays in use
    await app.sheet.read('isOpen').should.be.true()
    await app.pin('Cinder Coffee').read('isPressed').should.be.true()

    await app.inSheet('Make the sheet larger').click()
    await waitUntil(() => app.sheetTop < app.viewHeight * 0.1, { timeout: 3000 })
    // the large detent
    await app.sheet.read('activeSnapPoint').should.equal('1')
    await app.inSheet('Close').click()
    await waitUntil(() => !app.sheet.isOpen)

    await app.cover.open()
    const cover = await app.cover.boxOf('content')
    await the(cover.width).should.equal(375)
    // the cover fills the screen
    await the(cover.height).should.equal(app.viewHeight)
    await app.inCover('Cancel').click()
    await waitUntil(() => !app.cover.isOpen)
    await app.cover.read('isOpen').should.be.false()
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the map and the bars change sides', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosSheet /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const title = await app.bar.boxOf('titleElement')
    const add = await app.cover.boxOf('trigger')
    // the action of the bar is on the left of the title
    await the(add.right <= title.left).should.be.true()
    const map = await app.boxOf('map')
    const pin = await app.pin('Cinder Coffee').boxOf()
    // a pin near the start is in the right half
    await the(pin.left > map.left + map.width / 2).should.be.true()

    await app.sheet.open()
    await app.sheet.afterOpening()
    const heading = await app.sheet.boxOf('title')
    const close = await app.inSheet('Close').boxOf()
    // the buttons of the sheet are on the left of its title
    await the(close.right <= heading.left).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IosSheet /></div>
      </template>,
    )
    const app = new Shell()
    // the bar blurs what scrolls under it
    await app.bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    await app.sheet.open()
    await app.sheet.afterOpening()
    // and the sheet blurs the map
    await app.sheet.styleOf('content', 'backdrop-filter', '::before').should.include('blur')
    await a11yAudit()

    await render(<template><IosSheet /></template>)
    const opaque = new Shell()
    // no glass without the attribute
    await opaque.bar.styleOf('element', 'content', '::before').should.equal('none')
    await opaque.sheet.open()
    await opaque.sheet.afterOpening()
    // and the sheet is opaque
    await opaque.sheet.styleOf('content', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ios-sheet | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('Add a place goes to the rail, and back to the bar with no rail', async function () {
    await render(<template><IosSheet /></template>)
    const app = new Shell()
    const bar = new Region(() => app.bar.element)
    await app.read('hasShellToolbar').should.be.true()
    // in the rail
    await new Region(() => app.shellToolbar.element)
      .read('hasLabel', 'Add a place')
      .should.be.true()
    await bar.read('hasLabel', 'Add a place').should.be.false()
    // the button in the rail still opens the cover
    await app.cover.open()
    await app.cover.read('isOpen').should.be.true()
    await app.cover.close()
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await bar.read('hasLabel', 'Add a place').should.be.true()
  })
})

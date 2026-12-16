import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import IosToolbar from 'docs-app/examples/ios-toolbar'
import { Shell, phoneFrame } from 'docs-app/tests/helpers/harnesses/examples/ios-toolbar'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | ios-toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column, a bar at the top and a toolbar at the bottom', async function () {
    await render(<template><IosToolbar /></template>)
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

    await app.bar.read('title').should.equal('Inbox')
    await app.bar.read('largeTitle').should.equal('Inbox')
    // the toolbar is in the footer
    await app.read('toolbarInFooter').should.be.true()
    await app.classesOf('footer').should.include('jn-material')
    await app.attributeOf('footer', 'data-scroll-edge').should.equal('soft')
    await app.tools.read('label').should.equal('Mailbox')
    await app.tools.read('labels').should.eql(['Unread only', 'New message', 'Search mail'])
    await app.read('rows').should.have.length(12)

    await app.search.fillIn('invoice')
    await the(app.rows.map(row => row.title)).should.eql(['Fennel & Rye Bakery'])
    await app.search.clear()
    await app.tool('Unread only').click()
    await app.tool('Unread only').attributeOf('element', 'aria-pressed').should.equal('true')
    await app.read('rows').should.have.length(4)
    await app.tool('Unread only').click()

    await app.row('Ines Okafor').click()
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Ines Okafor')
    await app.stack.read('backLabel').should.equal('Inbox')
    await app.tools.read('label').should.equal('Message')
    await app.tools
      .read('labels')
      .should.eql(['Archive', 'Delete', 'Move to a folder', 'Reply', 'Forward'])

    await app.tools.focus()
    await app.tools.read('focusedLabel').should.equal('Archive')
    await app.tools.press('ArrowRight')
    // one tab stop, and the arrow keys
    await app.tools.read('focusedLabel').should.equal('Delete')

    await app.tool('Archive').click()
    // the message goes, and the list returns
    await app.stack.read('depth').should.equal(0)
    await app.read('rows').should.have.length(11)
    await a11yAudit()
  })

  test('on a phone: the toolbar stays at the bottom, a message pushes a screen and Back returns', async function () {
    const page = await phoneFrame('ios-toolbar')
    const app = new Shell({ within: page })
    // the full width
    await the((await app.boxOf()).width).should.equal(375)
    // no border
    await app.styleOf('element', 'border-left-width').should.equal('0px')
    const bottom = (await app.boxOf('footer')).bottom
    // the toolbar is at the bottom of the screen
    await the(bottom).should.equal(app.viewHeight)
    // and the list scrolls under it
    await app.read('contentOverflows').should.be.true()
    for (const control of app.tools.controls) {
      // a control is a 44px target
      await the((await app.tools.boxOf(control)).height >= 44).should.be.true()
    }

    await app.row('Ines Okafor').click()
    await app.stack.read('depth').should.equal(1)
    await app.tools.read('labels').should.have.length(5)
    for (const control of app.tools.controls) {
      const { width, height } = await app.tools.boxOf(control)
      // an action is a 44px target
      await the(width >= 44 && height >= 44).should.be.true()
    }

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Inbox')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the first action is at the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosToolbar /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await app.row('Ines Okafor').click()
    const first = await app.tool('Archive').boxOf()
    const last = await app.tool('Forward').boxOf()
    // the first action is on the right of the last
    await the(first.left >= last.right).should.be.true()
    const back = await app.stack.boxOf('backButton')
    const title = await app.bar.boxOf('titleElement')
    // Back is on the right of the title
    await the(back.left >= title.right).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IosToolbar /></div>
      </template>,
    )
    // the toolbar blurs what is under it
    await new Shell().styleOf('footer', 'backdrop-filter', '::before').should.include('blur')
    // and so does the bar at the top
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    await a11yAudit()

    await render(<template><IosToolbar /></template>)
    // no glass without the attribute
    await new Shell().styleOf('footer', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ios-toolbar | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the actions go to the rail, and the filter and the search stay at the bottom', async function () {
    await render(<template><IosToolbar /></template>)
    const app = new Shell()
    const bar = new Region(() => app.bar.element)
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('itemNames').should.eql(['Select', 'New message'])
    await bar.read('buttons').should.not.include('Select')
    await app.tools.read('labels').should.eql(['Unread only', 'Search mail'])

    await app.row('Ines Okafor').click()
    await app.shellToolbar
      .read('itemNames')
      .should.eql(['Archive', 'Delete', 'Move to a folder', 'Reply', 'Forward'])
    // the bottom row has nothing left, so it goes
    await app.tools.read('exists').should.be.false()
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await app.tools
      .read('labels')
      .should.eql(['Archive', 'Delete', 'Move to a folder', 'Reply', 'Forward'])
    await app.stack.back()
    await app.tools.read('labels').should.eql(['Unread only', 'New message', 'Search mail'])
    await bar.read('buttons').should.include('Select')
  })
})

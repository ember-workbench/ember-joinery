import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import IosStack from 'docs-app/examples/ios-stack'
import { Shell, phoneFrame } from 'docs-app/tests/helpers/harnesses/examples/ios-stack'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | ios-stack', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: the phone layout in a centred column, and a stack of three levels', async function () {
    await render(<template><IosStack /></template>)
    const app = new Shell()
    // only the content scrolls
    await app.read('isFullscreen').should.be.true()
    // a column of 30rem at most
    await app.styleOf('element', 'max-width').should.equal('480px')
    // in the centre
    const marginRight = await app.styleOf('element', 'margin-right')
    await app.styleOf('element', 'margin-left').should.equal(marginRight)
    // with a border at each side
    await app.styleOf('element', 'border-left-width').should.equal('1px')
    await app.styleOf('element', 'border-right-width').should.equal('1px')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Trails')
    await app.bar.read('hasLargeTitle').should.be.true()
    await app.bar.read('largeTitle').should.equal('Trails')
    await app.bar.read('isSticky').should.be.true()
    // no back button on the first screen
    await app.stack.read('backButton').should.be.null()
    await app.read('actions').should.eql(['Add a trail'])
    await app.read('rows').should.have.length(12)

    await app.row('Cedar Hollow Loop').click()
    await app.stack.read('depth').should.equal(1)
    await app.stack.read('direction').should.equal('push')
    // an inline title
    await app.bar.read('title').should.equal('Cedar Hollow Loop')
    await app.bar.read('hasLargeTitle').should.be.false()
    await app.stack.read('backLabel').should.equal('Trails')
    await app.read('actions').should.eql(['Trails', 'Share trail', 'Save trail'])
    // focus goes to the new screen
    await app.read('mainHasFocus').should.be.true()

    await app.row('Mill Bridge').click()
    await app.stack.read('depth').should.equal(2)
    await app.bar.read('title').should.equal('Mill Bridge')
    await app.read('topHeadings').should.equal(1)

    await app.stack.back()
    await app.stack.read('depth').should.equal(1)
    await app.stack.read('direction').should.equal('pop')
    await app.bar.read('title').should.equal('Cedar Hollow Loop')
    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Trails')
    await a11yAudit()
  })

  test('on a phone: the column fills the screen, a row pushes a screen and Back returns', async function () {
    const page = await phoneFrame('ios-stack')
    const app = new Shell({ within: page })
    // the full width
    await the((await app.boxOf()).width).should.equal(375)
    // no border
    await app.styleOf('element', 'border-left-width').should.equal('0px')
    const row = app.row('Cedar Hollow Loop')
    // a row is a 44px target
    await the((await row.boxOf()).height >= 44).should.be.true()

    await row.click()
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Cedar Hollow Loop')
    // and so is Back
    await the((await app.stack.boxOf('backButton')).height >= 44).should.be.true()
    for (const button of app.barButtons) {
      // `${button.label} is 44px`
      await the((await button.boxOf()).width >= 44).should.be.true()
    }

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Trails')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: Back is at the right of the title', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosStack /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const row = app.row('Cedar Hollow Loop')
    const text = await row.boxOf('content')
    const chevron = await row.boxOf('actions')
    // the text of a row is on the right of its chevron
    await the(text.left >= chevron.right).should.be.true()

    await row.click()
    const back = await app.stack.boxOf('backButton')
    const title = await app.bar.boxOf('titleElement')
    const actions = await app.bar.boxOf('trailing')
    // Back is on the right of the title
    await the(back.left >= title.right).should.be.true()
    // and the actions are on its left
    await the(actions.right <= title.left).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IosStack /></div>
      </template>,
    )
    // the bar blurs what scrolls under it
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    await a11yAudit()

    await render(<template><IosStack /></template>)
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ios-stack | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the actions of each screen go to the rail, and back to the bar with no rail', async function () {
    await render(<template><IosStack /></template>)
    const app = new Shell()
    const bar = new Region(() => app.bar.element)
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('itemNames').should.eql(['Add a trail'])
    await bar.read('hasLabel', 'Add a trail').should.be.false()

    await app.row('Cedar Hollow Loop').click()
    await app.shellToolbar.read('itemNames').should.eql(['Share trail', 'Save trail'])
    await bar.read('hasLabel', 'Share trail').should.be.false()
    await bar.read('hasLabel', 'Save trail').should.be.false()
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await bar.read('hasLabel', 'Save trail').should.be.true()
    await bar.read('hasLabel', 'Share trail').should.be.true()
  })
})

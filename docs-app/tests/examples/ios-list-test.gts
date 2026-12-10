import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  EmptyHarness,
  the,
  POSTURE_INPUTS,
  setupDevicePosture,
} from '@ember-joinery/test-support'
import IosList from 'docs-app/examples/ios-list'
import { Shell, phoneFrame } from 'docs-app/tests/helpers/harnesses/examples/ios-list'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

const refreshed = (app: Shell) => waitUntil(() => !app.pull.isRefreshing, { timeout: 3000 })

module('Example | ios-list', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column, sections with headers that stick, and row actions', async function () {
    await render(<template><IosList /></template>)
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

    await app.bar.read('title').should.equal('Notifications')
    await app.bar.read('largeTitle').should.equal('Notifications')
    await app.read('headerTexts').should.eql(['Today', 'Yesterday', 'Earlier'])
    const header = app.headers[0]!
    await app.styleOf(header, 'position').should.equal('sticky')
    // a header sticks below the bar
    await app.styleOf(header, 'top').should.equal('44px')
    // the indicator too
    await app.pull.styleOf('indicator', 'top').should.equal('44px')
    await app.read('rows').should.have.length(16)

    const row = app.row('Build 482 passed')
    await row.read('isUnread').should.be.true()
    await row.more
      .attributeOf('trigger', 'aria-label')
      .should.equal('More actions: Build 482 passed')
    await row.more.open()
    await row.more.read('items').should.eql(['Mark as read', 'Delete'])
    await row.more.select('Mark as read')
    await row.read('isUnread').should.be.false()

    await row.context.open()
    // the same actions
    await row.context.read('items').should.eql(['Mark as unread', 'Delete'])
    await row.context.select('Delete')
    await app.read('rows').should.have.length(15)
    await app.read('row', 'Build 482 passed').should.be.undefined()
    await a11yAudit()
  })

  test('Refresh gets a new row, and Clear shows the empty state', async function () {
    await render(<template><IosList /></template>)
    const app = new Shell()
    await app.action('Refresh').click()
    await app.pull.read('isRefreshing').should.be.true()
    await app.action('Refresh').read('isDisabled').should.be.true()
    await refreshed(app)
    await app.pull.read('announcement').should.equal('Updated')
    await app.read('rows').should.have.length(17)
    await app.rows[0]!.read('title').should.equal('Deploy to staging finished')

    await app.action('Clear').click()
    await app.read('rows').should.have.length(0)
    await app.read('headers').should.eql([])
    const empty = app.find(EmptyHarness)
    await empty.read('title').should.equal('No notifications')
    await a11yAudit()

    await new ButtonHarness({ within: empty }).click()
    await refreshed(app)
    // the button of the empty state refreshes too
    await app.read('rows').should.have.length(1)
    await a11yAudit()
  })

  test('on a phone: the list fills the screen, and a pull refreshes it', async function () {
    const page = await phoneFrame('ios-list')
    const app = new Shell({ within: page })
    // the full width
    await the((await app.boxOf()).width).should.equal(375)
    // no border
    await app.styleOf('element', 'border-left-width').should.equal('0px')
    // the list scrolls
    await app.read('mainScrolls').should.be.true()
    const targets = [app.action('Clear').element, app.action('Refresh').element]
    for (const target of [...targets, app.rows[0]!.more.trigger]) {
      const box = await app.boxOf(target)
      // a 44px target
      await the(box.height >= 44).should.be.true()
    }

    await app.pull.refresh()
    await app.pull.read('isRefreshing').should.be.true()
    await refreshed(app)
    await app.read('rows').should.have.length(17)
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the More button of a row is at the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosList /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const row = app.rows[0]!
    const text = await row.boxOf('content')
    const more = await row.more.boxOf('trigger')
    // More is on the left of the text of the row
    await the(more.right <= text.left).should.be.true()
    const clear = await app.action('Clear').boxOf()
    const refresh = await app.action('Refresh').boxOf()
    // and Clear is on the right of Refresh
    await the(clear.left >= refresh.right).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IosList /></div>
      </template>,
    )
    // the bar blurs what scrolls under it
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    await a11yAudit()

    await render(<template><IosList /></template>)
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ios-list | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('Refresh goes to the rail, and back to the bar with no rail', async function () {
    await render(<template><IosList /></template>)
    const app = new Shell()
    const bar = new Region(() => app.bar.element)
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('itemNames').should.eql(['Refresh'])
    await bar.read('hasLabel', 'Refresh').should.be.false()
    // Clear stays in the bar
    await bar.read('buttons').should.include('Clear')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await bar.read('hasLabel', 'Refresh').should.be.true()
  })
})

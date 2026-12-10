import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { EmptyHarness, the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import WebDashboard from 'docs-app/examples/web-dashboard'
import { phoneFrame, Shell } from 'docs-app/tests/helpers/harnesses/examples/web-dashboard'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-dashboard', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: metric cards, a bar chart and a table, in the sidebar frame', async function () {
    await render(<template><WebDashboard /></template>)
    const app = new Shell()
    await app.frame.read('layout').should.equal('alt')
    // the Sidebar is in the sidebar region
    await the(app.frame.sidebar.contains(app.container)).should.be.true()
    // the trigger is in the header
    await the(app.frame.header.contains(app.trigger)).should.be.true()
    await app.read('groupLabels').should.eql(['Analytics', 'Workspace'])
    await the(app.menuButtonLabels.slice(1, -1)).should.eql([
      'Dashboard',
      'Visitors',
      'Campaigns',
      'Team',
      'Settings',
    ])
    await app.menuButton('Dashboard').read('isActive').should.be.true()
    await app.menuButton('Dashboard').attributeOf('element', 'aria-current').should.equal('page')
    await app.read('mainCount').should.equal(1)
    await app.read('h1Count').should.equal(1)

    await app.page.read('title').should.equal('Dashboard')
    // the date range is an action
    await the(app.page.actions.contains(app.range.trigger)).should.be.true()
    await app.range.read('label').should.equal('Date range')
    await app.range.read('valueText').should.equal('Last 30 days')
    await app.page.textOf('actions').should.include('Export')
    // the tabs are in the header
    await the(app.page.headerFooter.contains(app.tabs.list)).should.be.true()
    await app.tabs.read('tabValues').should.eql(['overview', 'analytics', 'reports'])
    await app.tabs.read('selected').should.equal('overview')

    await the(app.metrics.map(card => [card.description, card.title])).should.eql([
      ['Revenue', '$48,290'],
      ['Visitors', '128,400'],
      ['Sign-ups', '3,912'],
      ['Conversion', '3.05%'],
    ])
    // the chart has a text alternative
    await app.attributeOf('chart', 'aria-label').should.include('Visitors by week')
    await app.activity.read('columns').should.eql(['Event', 'Account', 'Plan', 'Date', 'Amount'])
    await app.activity.read('rowCount').should.equal(12)
    await app
      .attributeOf('activityRegion', 'aria-labelledby')
      .should.equal('web-dashboard-activity')
    // the region has a name
    await app.textOf('activityName').should.equal('Recent activity')
    await app.attributeOf('activityRegion', 'tabindex').should.equal('0')

    await app.range.open()
    await app.range.select('7d')
    await app.range.read('valueText').should.equal('Last 7 days')
    // the metrics follow the range
    await app.metrics[0]!.read('title').should.equal('$11,740')

    await app.tabs.select('reports')
    await app.tabs.read('isShown', 'reports').should.be.true()
    await app.page.find(EmptyHarness).read('title').should.equal('No reports yet')
    await app.tabs.select('analytics')
    await app.tabs.textOf('panel').should.include('Traffic by channel')

    await app.user.open()
    await app.user.read('items').should.eql(['Account', 'Billing', 'Log out'])
    await app.user.close()
    await a11yAudit()
  })

  test('on a phone: the sidebar is a sheet, the cards stack, and the table scrolls sideways', async function () {
    const page = await phoneFrame('web-dashboard')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isMobile)
    // a sheet, closed
    await app.read('isOpen').should.be.false()
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.triggerHeight >= 44)
    // a touch target of 44px
    await the((await app.boxOf('trigger')).height >= 44).should.be.true()
    await app.toggle()
    await app.sheet.read('isOpen').should.be.true()
    // the same sidebar, in the sheet
    await the(app.menuButtonLabels.includes('Campaigns')).should.be.true()
    await app.sheet.close()
    await app.read('isOpen').should.be.false()

    const first = await app.metrics[0]!.boxOf()
    const second = await app.metrics[1]!.boxOf()
    // one column
    await the(first.left).should.equal(second.left)
    // the cards stack
    await the(second.top >= first.bottom).should.be.true()
    // the table is wider than its region
    await app.read('activityScrolls').should.be.true()
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the content', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebDashboard /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await waitUntil(() => app.side === 'right')
    const nav = await app.boxOf('container')
    const content = await app.page.boxOf()
    // the sidebar starts where the content ends
    await the(nav.left >= content.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebDashboard /></div>
      </template>,
    )
    // the header blurs what scrolls under it
    await new Shell().frame.styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    // the sidebar is a material
    await new Shell().frame.classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebDashboard /></template>)
    // no glass without the attribute
    await new Shell().frame.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-dashboard | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the sidebar trigger and Export go to the rail, and come back without it', async function () {
    await render(<template><WebDashboard /></template>)
    const app = new Shell()
    const header = new Region(() => app.frame.header)
    const actions = new Region(() => app.page.actions)
    await app.frame.read('hasShellToolbar').should.be.true()
    await app.frame.shellToolbar.read('controlNames').should.eql(['Toggle Sidebar'])
    await app.frame.shellToolbar.read('itemNames').should.eql(['Export'])
    await header.read('buttons').should.not.include('Toggle Sidebar')
    await actions.read('buttons').should.not.include('Export')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.frame.read('hasShellToolbar').should.be.false()
    await header.read('buttons').should.include('Toggle Sidebar')
    await actions.read('buttons').should.include('Export')
  })
})

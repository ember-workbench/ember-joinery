import { module, test } from 'qunit'
import { setupApplicationTest } from 'test-app/tests/helpers'
import { currentURL, getRootElement, visit } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, DropdownMenuHarness, SidebarHarness, the } from '@ember-joinery/test-support'
import { SHELLS, demo, shellGroups } from 'test-app/components/demo/shells'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import { DataTableHarness } from '@ember-joinery/data-table/test-support'
import {
  SettingsDialog,
  DemoSidebar,
  Demo,
} from 'test-app/tests/helpers/harnesses/application/demo'

/**
 * Upstream draws the avatar's initials `--muted-foreground` on `--muted`, under the 4.5:1 WCAG
 * AA asks of their text (the Avatar page's Accessibility notes say how an app can darken it).
 * So the audit runs every rule but colour contrast over the whole demo, then colour contrast
 * over all of it but the initials.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]']],
  runOnly: ['color-contrast'],
}

module('Application | the live demo', function (hooks) {
  setupApplicationTest(hooks)

  test('the dashboard: its sidebar, section cards, chart and table', async function () {
    await visit('/')
    const sidebar = new SidebarHarness('demo')
    await sidebar.read('variant').should.equal('inset')
    await sidebar.read('state').should.equal('expanded')
    await sidebar.read('groupLabels').should.eql(['Documents'])
    // Settings is a route
    await sidebar.menuButton('Settings').read('href').should.equal('/settings')

    await the(
      CardHarness.findAll()
        .slice(0, 4)
        .map(card => card.description),
    ).should.eql(['Total Revenue', 'New Customers', 'Active Accounts', 'Growth Rate'])
    await the(new ChartHarness().series.length).should.equal(2)
    const table = new DataTableHarness()
    await table.read('rowCount').should.equal(10)
    await the(table.column('header')[0]).should.equal('Cover page')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)
  })

  test("Tailwind's utilities lay the demo out, and only the demo", async function () {
    await visit('/')
    const sidebar = new DemoSidebar()
    // in the demo, `flex` lays out
    await sidebar.styleOf('header', 'display').should.equal('flex')
    // --spacing is set
    await sidebar.styleOf('container', 'width').should.equal('288px')

    const outside = document.createElement('div')
    outside.className = 'flex'
    getRootElement().append(outside)
    try {
      // outside it, nothing
      await sidebar.styleOf(outside, 'display').should.equal('block')
    } finally {
      outside.remove()
    }
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)
  })

  test("the sidebar's Settings opens the settings dialog, a section at a time", async function () {
    await visit('/')
    const settings = new SidebarHarness('demo').menuButton('Settings')
    await settings.click()
    await the(currentURL()).should.equal('/settings')
    const dialog = new SettingsDialog()
    await dialog.read('isOpen').should.be.true()
    await dialog.read('label').should.equal('Settings')
    // it opens with focus on its panel, as the block does
    await dialog.isFocusedAt('panel').should.be.true()
    // upstream's, until one is picked
    await dialog.read('section').should.equal('Messages & media')
    await dialog.breadcrumb.read('current').should.equal('Messages & media')

    await dialog.sections.menuButton('Appearance').click()
    await the(currentURL()).should.equal('/settings?section=Appearance')
    await dialog.read('section').should.equal('Appearance')
    await dialog.breadcrumb.read('current').should.equal('Appearance')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)

    await dialog.pressEscape()
    // closing it goes back to the dashboard
    await the(currentURL()).should.equal('/')
    await dialog.read('exists').should.be.false()
    // and focus goes back to the link that opened it
    await settings.read('isFocused').should.be.true()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)
  })

  test('a section has a URL of its own', async function () {
    await visit('/settings?section=Advanced')
    const dialog = new SettingsDialog()
    await dialog.read('isOpen').should.be.true()
    await dialog.read('section').should.equal('Advanced')
    await dialog.breadcrumb.read('current').should.equal('Advanced')
    await dialog.breadcrumb.clickLink('Settings')
    // the breadcrumb's Settings
    await the(currentURL()).should.equal('/settings')
    await dialog.read('section').should.equal('Messages & media')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)
  })
})

module('Application | the live demo | shells', function (hooks) {
  setupApplicationTest(hooks)
  hooks.afterEach(() => {
    demo.glass = false
  })

  const demoRoot = () => new Demo()

  test('the switcher lists the dashboard, glass, and every shell by family', async function () {
    await visit('/')
    const menu = new DropdownMenuHarness('shells')
    await menu.open()
    // a group for each family that has shells
    await menu.read('labels').should.eql(shellGroups().map(group => group.family))
    await the(menu.items.slice(0, 2)).should.eql(['Dashboard', 'Glass'])
    // and an item for each shell
    await menu.read('items').should.have.length(SHELLS.length + 2)
    await menu.attributeOf(menu.item('Dashboard'), 'aria-current').should.equal('page')
    const [first] = SHELLS
    // each shell is a link to its route
    await the(
      menu.itemElements.some(item => item.getAttribute('href') === `/shells/${first}`),
    ).should.be.true()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)
  })

  test('a shell takes the place of the dashboard, and the switcher goes back', async function () {
    const [first] = SHELLS
    await visit(`/shells/${first}`)
    await the(currentURL()).should.equal(`/shells/${first}`)
    // the dashboard is gone
    await new SidebarHarness('demo').read('exists').should.be.false()
    // the screen has one main: the shell's
    await demoRoot().read('mains').should.have.length(1)

    const menu = new DropdownMenuHarness('shells')
    await menu.open()
    await menu.attributeOf(menu.item('Dashboard'), 'aria-current').should.be.null()
    await menu.select('Dashboard')
    await the(currentURL()).should.equal('/')
    // the dashboard is back
    await new SidebarHarness('demo').read('exists').should.be.true()
  })

  test('Glass asks for glass on the whole demo', async function () {
    await visit('/shells/web-sidebar')
    await demoRoot().attributeOf('root', 'data-jn-material').should.be.null()
    const menu = new DropdownMenuHarness('shells')
    await menu.open()
    await menu.read('isChecked', 'Glass').should.be.false()
    await menu.select('Glass')
    await demoRoot().attributeOf('root', 'data-jn-material').should.equal('glass')
    // a shell's bar is then glass
    await demoRoot().styleOf('bar', 'backdrop-filter', '::before').should.include('blur')
    await menu.open()
    await menu.read('isChecked', 'Glass').should.be.true()
  })

  test('an address with no shell says so', async function () {
    await visit('/shells/no-such-shell')
    await demoRoot().locate(demoRoot().missingShell('no-such-shell')).should.not.be.absent()
    await demoRoot().read('mains').should.have.length(1)
    await a11yAudit()
  })

  for (const name of SHELLS) {
    test(`/shells/${name} renders the guide's shell, laid out by Tailwind's utilities`, async function () {
      await visit(`/shells/${name}`)
      await demoRoot().locate(demoRoot().missingShell()).should.be.absent()
      // one main
      await demoRoot().read('mains').should.have.length(1)
      // and a heading
      await demoRoot().locate('heading').should.not.be.absent()
      // which is on the screen
      await the((await demoRoot().boxOf(demoRoot().mains[0]!)).height).should.be.above(0)
    })
  }
})

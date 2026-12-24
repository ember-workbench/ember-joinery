import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, TabsHarness, the } from '@ember-joinery/test-support'
import TabsDemo from 'docs-app/examples/tabs-demo'

/** Each tab's card: its title, the start of its description, and what it says. */
const CARDS = {
  overview: [
    'Overview',
    'View your key metrics',
    'You have 12 active projects and 3 pending tasks.',
  ],
  analytics: ['Analytics', 'Track performance', 'Page views are up 25% compared to last month.'],
  reports: [
    'Reports',
    'Generate and download',
    'You have 5 reports ready and available to export.',
  ],
  settings: ['Settings', 'Manage your account', 'Configure notifications, security, and themes.'],
} as const

module('Example | tabs-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('each tab shows its own card', async function () {
    await render(<template><TabsDemo /></template>)
    const tabs = new TabsHarness()
    await tabs.read('tabValues').should.eql(['overview', 'analytics', 'reports', 'settings'])
    await tabs.read('selected').should.equal('overview')
    // w-[400px]
    await tabs.styleOf('element', 'width').should.equal('400px')

    for (const [value, [title, description, content]] of Object.entries(CARDS)) {
      await tabs.select(value)
      await tabs.read('selected').should.equal(value)
      const card = new CardHarness({ within: tabs.panel! })
      // `${value}: its title`
      await card.read('title').should.equal(title)
      // `${value}: its description`
      await the(card.description.startsWith(description)).should.be.true()
      // `${value}: its content`
      await card.textOf('content').should.equal(content)
      for (const other of tabs.tabValues) {
        if (other !== value)
          // `${value}: ${other} is hidden`
          if (other !== value) await tabs.read('isShown', other).should.be.false()
      }
    }

    const last = new CardHarness({ within: tabs.panel! })
    // text-sm
    await last.styleOf('content', 'font-size').should.equal('14px')
    await a11yAudit()
  })

  test('the arrow keys move between the tabs, and focus selects', async function () {
    await render(<template><TabsDemo /></template>)
    const tabs = new TabsHarness()
    await tabs.focus('overview')
    await tabs.press('ArrowRight')
    await tabs.read('selected').should.equal('analytics')
    await tabs.press('End')
    await tabs.read('selected').should.equal('settings')
    await new CardHarness({ within: tabs.panel! }).read('title').should.equal('Settings')
    await a11yAudit()
  })
})

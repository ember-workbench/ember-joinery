import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  DocumentHarness,
  DropdownMenuHarness,
  setupColorScheme,
  the,
} from '@ember-joinery/test-support'
import DarkModeToggle from 'docs-app/examples/dark-mode-toggle'

module('Example | dark-mode-toggle', function (hooks) {
  setupRenderingTest(hooks)
  // Each test starts with nothing saved, on a system that prefers light.
  const system = setupColorScheme(hooks, { system: 'light' })

  test('an icon button opens Light, Dark and System; the choice is applied and saved', async function () {
    const page = new DocumentHarness()
    await render(<template><DarkModeToggle /></template>)
    const toggle = new ButtonHarness()
    const menu = new DropdownMenuHarness()
    // named by its screen-reader text
    await toggle.read('label').should.equal('Toggle theme')
    await toggle.read('variant').should.equal('outline')
    await toggle.read('size').should.equal('icon')
    await menu.read('trigger').should.equal(toggle.element)

    await menu.open()
    await menu.read('items').should.eql(['Light', 'Dark', 'System'])
    await menu.read('align').should.equal('end')
    await a11yAudit()

    await menu.select('Dark')
    // choosing closes the menu
    await menu.read('isOpen').should.be.false()
    await page.classesOf('html').should.include('dark')
    // saved for the next visit
    await the(system.stored).should.equal('dark')

    await menu.open()
    await menu.select('System')
    // the system prefers light
    await page.classesOf('html').should.not.include('dark')
    system.setSystem('dark')
    await settled()
    // and it follows the system
    await page.classesOf('html').should.include('dark')
    await a11yAudit()
  })
})

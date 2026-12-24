import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DocumentHarness, setupColorScheme, the } from '@ember-joinery/test-support'
import ColorSchemeModeToggle from 'docs-app/examples/color-scheme-mode-toggle'
import { ModeToggleHarness } from 'docs-app/tests/helpers/harnesses/examples/color-scheme-mode-toggle'

module('Example | color-scheme-mode-toggle', function (hooks) {
  setupRenderingTest(hooks)
  // Each test starts with nothing saved, on a system that prefers light.
  const system = setupColorScheme(hooks, { system: 'light' })

  test('it follows the system until you choose, and saves the choice', async function () {
    const page = new DocumentHarness()
    await render(<template><ColorSchemeModeToggle /></template>)
    const toggle = new ModeToggleHarness()
    await toggle.read('status').should.equal('The page is light.')
    // System is the default
    await toggle.read('chosen').should.equal('system')

    system.setSystem('dark')
    await settled()
    // the OS switched to dark mode
    await toggle.read('status').should.equal('The page is dark.')
    await page.classesOf('html').should.include('dark')

    await toggle.choose('light')
    await toggle.read('chosen').should.equal('light')
    await toggle.read('status').should.equal('The page is light.')
    await page.classesOf('html').should.not.include('dark')
    // saved for the next visit
    await the(system.stored).should.equal('light')
    await a11yAudit()
  })
})

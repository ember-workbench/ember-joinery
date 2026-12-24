import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShellHarness, the } from '@ember-joinery/test-support'
import AppShellAlt from 'docs-app/examples/app-shell-alt'

module('Example | app-shell-alt', function (hooks) {
  setupRenderingTest(hooks)

  test('the sidebar runs the full height, beside the header', async function () {
    await render(<template><AppShellAlt /></template>)
    const shell = new AppShellHarness()
    await shell.read('layout').should.equal('alt')
    const sidebar = await shell.boxOf('sidebar')
    const header = await shell.boxOf('header')
    // they start together
    await the(Math.abs(sidebar.top - header.top) <= 1).should.be.true()
    // the header is beside the sidebar
    await the(sidebar.right <= header.left + 1).should.be.true()
    await a11yAudit()
  })
})

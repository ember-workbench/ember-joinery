import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SwitchHarness } from '@ember-joinery/test-support'
import AppShellToolbar from 'docs-app/examples/app-shell-toolbar'
import { Studio } from 'docs-app/tests/helpers/harnesses/examples/app-shell-toolbar'

module('Example | app-shell-toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('the page actions are in the rail, and in place without it', async function () {
    await render(<template><AppShellToolbar /></template>)
    const shell = new Studio()
    await shell.read('hasShellToolbar').should.be.true()
    const rail = shell.shellToolbar
    await rail.read('label').should.equal('Toolbar')
    await rail.read('itemNames').should.eql(['New post', 'Refresh'])
    // the sidebar trigger is in the rail
    await rail.read('controls').should.have.length(1)
    // and not in the header
    await shell.read('headerHasTrigger').should.be.false()
    await a11yAudit()

    await new SwitchHarness().toggle()
    await shell.read('hasShellToolbar').should.be.false()
    // the actions are in place
    await shell.textOf('main').should.include('New post')
    // the trigger is back in the header
    await shell.read('headerHasTrigger').should.be.true()
    await a11yAudit()
  })
})

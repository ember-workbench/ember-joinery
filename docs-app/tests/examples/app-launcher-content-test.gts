import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppLauncherHarness, ButtonHarness, the } from '@ember-joinery/test-support'
import AppLauncherContent from 'docs-app/examples/app-launcher-content'

module('Example | app-launcher-content', function (hooks) {
  setupRenderingTest(hooks)

  test('the button in the app does its own action', async function () {
    await render(<template><AppLauncherContent /></template>)
    const launcher = new AppLauncherHarness()
    await the(launcher.descriptionOf('Mail')).should.equal('3 unread messages')

    await new ButtonHarness().click()
    await the(launcher.descriptionOf('Mail')).should.equal('0 unread messages')
    await a11yAudit()
  })
})

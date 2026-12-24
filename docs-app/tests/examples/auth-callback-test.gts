import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AuthCallbackHarness } from '@ember-joinery/auth/test-support'
import AuthCallbackExample from 'docs-app/examples/auth-callback'

module('Example | auth-callback', function (hooks) {
  setupRenderingTest(hooks)

  test('it shows the provider error, an old link, then a sign-in', async function (assert) {
    await render(<template><AuthCallbackExample /></template>)
    const callback = new AuthCallbackHarness()
    await callback
      .read('reason')
      .should.equal('Auth0 said: “access_denied: The user cancelled the sign-in.”.')
    await a11yAudit()

    await click('button:nth-of-type(3)')
    await callback
      .read('reason')
      .should.equal('This sign-in link is old or was used before. Start again.')

    await click('button:nth-of-type(1)')
    assert.dom('[role="status"]').hasText('Signed in. The app now goes to /studio/posts.')
    await a11yAudit()
  })
})

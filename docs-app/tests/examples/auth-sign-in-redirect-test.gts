import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { session, type MemoryAdapter } from '@ember-joinery/auth'
import { SignInFormHarness } from '@ember-joinery/auth/test-support'
import AuthSignInRedirectExample from 'docs-app/examples/auth-sign-in-redirect'

module('Example | auth-sign-in-redirect', function (hooks) {
  setupRenderingTest(hooks)

  test('one button goes to the provider with the return path', async function (assert) {
    await render(<template><AuthSignInRedirectExample /></template>)
    const form = new SignInFormHarness()
    await form.read('hasPasswordFields').should.be.false()
    await form.signInButton.read('text').should.equal('Continue with Auth0')

    await form.signInButton.click()
    const adapter = session(this.owner).adapter as MemoryAdapter
    assert.deepEqual(adapter.signIns, ['/studio/posts'])
    await a11yAudit()
  })
})

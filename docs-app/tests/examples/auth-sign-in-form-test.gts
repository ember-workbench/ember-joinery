import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SignInFormHarness } from '@ember-joinery/auth/test-support'
import AuthSignInFormExample from 'docs-app/examples/auth-sign-in-form'

module('Example | auth-sign-in-form', function (hooks) {
  setupRenderingTest(hooks)

  test('a wrong password shows the error, and the right one signs in', async function (assert) {
    await render(<template><AuthSignInFormExample /></template>)
    const form = new SignInFormHarness()
    await form.read('title').should.equal('Sign in to the studio')
    await form.read('hasPasskeyButton').should.be.true()

    await form.signIn('joe', 'wrong')
    await form.read('error').should.equal('The user name or password is not correct.')
    await a11yAudit()

    await form.signIn('joe', 'secret')
    assert.dom('[role="status"]').hasText('Signed in. The app now goes to /studio/posts.')
    await a11yAudit()
  })
})

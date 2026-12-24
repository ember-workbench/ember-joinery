import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { UserMenuHarness } from '@ember-joinery/auth/test-support'
import AuthUserMenuExample from 'docs-app/examples/auth-user-menu'

module('Example | auth-user-menu', function (hooks) {
  setupRenderingTest(hooks)

  test('the menu has the user, Passkeys and Sign out', async function (assert) {
    await render(<template><AuthUserMenuExample /></template>)
    const menu = new UserMenuHarness()
    await menu.openWithKeyboard()
    await menu.read('items').should.eql(['Passkeys', 'Sign out'])
    await a11yAudit()

    await menu.select('Passkeys')
    assert.dom('[role="status"]').hasText('The app now opens the passkeys page.')

    await menu.signOut()
    assert.dom('[data-test-jn="button"][data-test-jn-name="sign-in"]').hasText('Sign in')
    await a11yAudit()
  })
})

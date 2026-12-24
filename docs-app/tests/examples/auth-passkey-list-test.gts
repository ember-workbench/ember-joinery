import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PasskeyListHarness } from '@ember-joinery/auth/test-support'
import AuthPasskeyListExample from 'docs-app/examples/auth-passkey-list'

module('Example | auth-passkey-list', function (hooks) {
  setupRenderingTest(hooks)

  test('a passkey is added with the New badge, then removed', async function () {
    await render(<template><AuthPasskeyListExample /></template>)
    const list = new PasskeyListHarness()
    await list.read('isEmpty').should.be.true()

    await list.add()
    await list.read('names').should.eql(['iCloud Keychain'])
    await list.read('newNames').should.eql(['iCloud Keychain'])
    await a11yAudit()

    await list.remove('iCloud Keychain')
    await list.read('isEmpty').should.be.true()
    await a11yAudit()
  })
})

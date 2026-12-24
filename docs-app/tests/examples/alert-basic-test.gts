import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertHarness } from '@ember-joinery/test-support'
import AlertBasic from 'docs-app/examples/alert-basic'

module('Example | alert-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('an icon, a title and a description', async function () {
    await render(<template><AlertBasic /></template>)
    const alert = new AlertHarness()
    await alert.read('title').should.equal('Account updated successfully')
    await alert
      .read('description')
      .should.equal(
        'Your profile information has been saved. Changes will be reflected immediately.',
      )
    await alert.read('hasIcon').should.be.true()
    // max-w-md
    await alert.styleOf('element', 'max-width').should.equal('448px')
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertHarness, ButtonHarness, the } from '@ember-joinery/test-support'
import AlertAction from 'docs-app/examples/alert-action'

module('Example | alert-action', function (hooks) {
  setupRenderingTest(hooks)

  test('an extra-small button in the top corner', async function () {
    await render(<template><AlertAction /></template>)
    const alert = new AlertHarness()
    await alert.read('title').should.equal('Dark mode is now available')
    await alert.read('hasIcon').should.be.false()
    const enable = alert.find(ButtonHarness)
    await enable.read('label').should.equal('Enable')
    await enable.read('size').should.equal('xs')
    await enable.read('variant').should.equal('default')

    const box = await alert.boxOf()
    const button = await enable.boxOf()
    // on the inline end
    await the(button.left > box.left + box.width / 2).should.be.true()
    // at the top
    await the(button.top < box.top + box.height / 2).should.be.true()
    // room for it
    await alert.styleOf('element', 'padding-right').should.equal('72px')
    await a11yAudit()
  })
})

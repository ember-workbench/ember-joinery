import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness } from '@ember-joinery/test-support'
import ButtonDestructive from 'docs-app/examples/button-destructive'

module('Example | button-destructive', function (hooks) {
  setupRenderingTest(hooks)

  test('a destructive button', async function () {
    await render(<template><ButtonDestructive /></template>)
    const button = new ButtonHarness()
    await button.read('variant').should.equal('destructive')
    await button.read('size').should.equal('default')
    await button.read('label').should.equal('Destructive')
    await button.tagNameOf().should.equal('button')
    await a11yAudit()
  })
})

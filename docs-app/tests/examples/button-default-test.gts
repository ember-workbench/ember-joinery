import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness } from '@ember-joinery/test-support'
import ButtonDefault from 'docs-app/examples/button-default'

module('Example | button-default', function (hooks) {
  setupRenderingTest(hooks)

  test('a default button', async function () {
    await render(<template><ButtonDefault /></template>)
    const button = new ButtonHarness()
    await button.read('variant').should.equal('default')
    await button.read('size').should.equal('default')
    await button.read('label').should.equal('Button')
    await button.tagNameOf().should.equal('button')
    await a11yAudit()
  })
})

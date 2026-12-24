import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness } from '@ember-joinery/test-support'
import ButtonSecondary from 'docs-app/examples/button-secondary'

module('Example | button-secondary', function (hooks) {
  setupRenderingTest(hooks)

  test('a secondary button', async function () {
    await render(<template><ButtonSecondary /></template>)
    const button = new ButtonHarness()
    await button.read('variant').should.equal('secondary')
    await button.read('size').should.equal('default')
    await button.read('label').should.equal('Secondary')
    await button.tagNameOf().should.equal('button')
    await a11yAudit()
  })
})

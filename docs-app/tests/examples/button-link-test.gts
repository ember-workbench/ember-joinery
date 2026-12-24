import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness } from '@ember-joinery/test-support'
import ButtonLink from 'docs-app/examples/button-link'

module('Example | button-link', function (hooks) {
  setupRenderingTest(hooks)

  test('a link button', async function () {
    await render(<template><ButtonLink /></template>)
    const button = new ButtonHarness()
    await button.read('variant').should.equal('link')
    await button.read('size').should.equal('default')
    await button.read('label').should.equal('Link')
    await button.tagNameOf().should.equal('button')
    await a11yAudit()
  })
})

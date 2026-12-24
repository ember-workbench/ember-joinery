import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness } from '@ember-joinery/test-support'
import ButtonOutline from 'docs-app/examples/button-outline'

module('Example | button-outline', function (hooks) {
  setupRenderingTest(hooks)

  test('a outline button', async function () {
    await render(<template><ButtonOutline /></template>)
    const button = new ButtonHarness()
    await button.read('variant').should.equal('outline')
    await button.read('size').should.equal('default')
    await button.read('label').should.equal('Outline')
    await button.tagNameOf().should.equal('button')
    await a11yAudit()
  })
})

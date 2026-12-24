import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness } from '@ember-joinery/test-support'
import ButtonGhost from 'docs-app/examples/button-ghost'

module('Example | button-ghost', function (hooks) {
  setupRenderingTest(hooks)

  test('a ghost button', async function () {
    await render(<template><ButtonGhost /></template>)
    const button = new ButtonHarness()
    await button.read('variant').should.equal('ghost')
    await button.read('size').should.equal('default')
    await button.read('label').should.equal('Ghost')
    await button.tagNameOf().should.equal('button')
    await a11yAudit()
  })
})

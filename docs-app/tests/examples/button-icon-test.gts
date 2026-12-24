import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, IconHarness } from '@ember-joinery/test-support'
import ButtonIcon from 'docs-app/examples/button-icon'

module('Example | button-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('a square outline button with only an icon', async function () {
    await render(<template><ButtonIcon /></template>)
    const button = new ButtonHarness()
    await button.read('size').should.equal('icon')
    await button.read('variant').should.equal('outline')
    await button.read('label').should.equal('Upgrade')
    await button.find(IconHarness).read('exists').should.be.true()
    await button.styleOf('element', 'width').should.equal('32px')
    await a11yAudit()
  })
})

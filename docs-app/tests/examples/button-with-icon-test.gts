import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, IconHarness } from '@ember-joinery/test-support'
import ButtonWithIcon from 'docs-app/examples/button-with-icon'

module('Example | button-with-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('a small button with an icon before its text', async function () {
    await render(<template><ButtonWithIcon /></template>)
    const button = new ButtonHarness()
    await button.read('label').should.equal('New Branch')
    await button.read('size').should.equal('sm')
    const icon = button.find(IconHarness)
    await icon.read('isDecorative').should.be.true()
    // size-3.5 in a small button
    await icon.styleOf('element', 'width').should.equal('14px')
    await a11yAudit()
  })
})

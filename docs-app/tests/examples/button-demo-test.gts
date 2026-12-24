import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, IconHarness } from '@ember-joinery/test-support'
import ButtonDemo from 'docs-app/examples/button-demo'

module('Example | button-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('an outline button, and an icon button named for screen readers', async function () {
    await render(<template><ButtonDemo /></template>)
    const [text, icon] = ButtonHarness.findAll()

    await text!.read('label').should.equal('Button')
    await text!.read('variant').should.equal('outline')

    await icon!.read('size').should.equal('icon')
    // named by aria-label
    await icon!.read('label').should.equal('Submit')
    // it shows only the icon
    await icon!.read('text').should.equal('')
    // the icon itself is hidden
    await icon!.find(IconHarness).read('isDecorative').should.be.true()
    await a11yAudit()
  })
})

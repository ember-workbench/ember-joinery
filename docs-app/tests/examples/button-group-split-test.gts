import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, IconHarness } from '@ember-joinery/test-support'
import ButtonGroupSplit from 'docs-app/examples/button-group-split'

module('Example | button-group-split', function (hooks) {
  setupRenderingTest(hooks)

  test('a button, a separator and an icon button: a split button', async function () {
    await render(<template><ButtonGroupSplit /></template>)
    const group = new ButtonGroupHarness()
    const [main, more] = group.buttons
    await main!.read('label').should.equal('Button')
    await more!.read('label').should.equal('Add')
    await more!.read('size').should.equal('icon')
    await more!.find(IconHarness).read('isDecorative').should.be.true()
    await group.read('separators').should.have.length(1)
    // joined
    await main!.styleOf('element', 'border-top-right-radius').should.equal('0px')
    await more!.styleOf('element', 'border-top-left-radius').should.equal('0px')
    await a11yAudit()
  })
})

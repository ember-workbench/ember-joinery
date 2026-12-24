import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, the } from '@ember-joinery/test-support'
import ButtonGroupOrientation from 'docs-app/examples/button-group-orientation'

module('Example | button-group-orientation', function (hooks) {
  setupRenderingTest(hooks)

  test('two icon buttons, stacked, in a named group', async function () {
    await render(<template><ButtonGroupOrientation /></template>)
    const group = new ButtonGroupHarness()
    await group.read('orientation').should.equal('vertical')
    await group.read('label').should.equal('Media controls')
    await group.styleOf('element', 'flex-direction').should.equal('column')
    const [plus, minus] = group.buttons
    await plus!.read('label').should.equal('Increase')
    await minus!.read('label').should.equal('Decrease')
    // one above the other
    await the((await minus!.boxOf()).top > (await plus!.boxOf()).top).should.be.true()
    await plus!.styleOf('element', 'border-bottom-left-radius').should.equal('0px')
    await a11yAudit()
  })
})

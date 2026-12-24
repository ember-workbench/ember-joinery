import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleGroupHarness } from '@ember-joinery/test-support'
import ToggleGroupSpacing from 'docs-app/examples/toggle-group-spacing'

module('Example | toggle-group-spacing', function (hooks) {
  setupRenderingTest(hooks)

  test('items two steps apart', async function () {
    await render(<template><ToggleGroupSpacing /></template>)
    const group = new ToggleGroupHarness()
    await group.read('spacing').should.equal(2)
    await group.styleOf('element', 'column-gap').should.equal('8px')
    // each its own corners
    await group.styleOf(group.item('bottom'), 'border-top-left-radius').should.equal('8px')
    await a11yAudit()
  })
})

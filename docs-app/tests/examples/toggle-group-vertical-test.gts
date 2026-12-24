import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleGroupHarness, tab } from '@ember-joinery/test-support'
import ToggleGroupVertical from 'docs-app/examples/toggle-group-vertical'

module('Example | toggle-group-vertical', function (hooks) {
  setupRenderingTest(hooks)

  test('stacked, with bold and italic on', async function () {
    await render(<template><ToggleGroupVertical /></template>)
    const group = new ToggleGroupHarness()
    await group.read('orientation').should.equal('vertical')
    await group.styleOf('element', 'flex-direction').should.equal('column')
    await group.read('value').should.eql(['bold', 'italic'])
    await tab()
    await group.press('ArrowDown')
    // the down arrow moves on
    await group.read('focused').should.equal('italic')
    await group.toggle('underline')
    await group.read('value').should.eql(['bold', 'italic', 'underline'])
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleGroupHarness, tab } from '@ember-joinery/test-support'
import ToggleGroupDemo from 'docs-app/examples/toggle-group-demo'

module('Example | toggle-group-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('three outline toggles, any of them on', async function () {
    await render(<template><ToggleGroupDemo /></template>)
    const group = new ToggleGroupHarness()
    await group.read('type').should.equal('multiple')
    await group.read('variant').should.equal('outline')
    await group.read('itemValues').should.eql(['bold', 'italic', 'strikethrough'])
    await group.read('label', 'strikethrough').should.equal('Toggle strikethrough')
    await tab()
    // Tab enters on the first item
    await group.read('focused').should.equal('bold')
    await group.press('ArrowRight')
    // the arrows move between them
    await group.read('focused').should.equal('italic')
    await group.toggle('bold')
    await group.toggle('italic')
    await group.read('value').should.eql(['bold', 'italic'])
    await a11yAudit()
  })
})

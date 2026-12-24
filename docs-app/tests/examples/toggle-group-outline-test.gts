import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleGroupHarness } from '@ember-joinery/test-support'
import ToggleGroupOutline from 'docs-app/examples/toggle-group-outline'

module('Example | toggle-group-outline', function (hooks) {
  setupRenderingTest(hooks)

  test('one of two, All to start', async function () {
    await render(<template><ToggleGroupOutline /></template>)
    const group = new ToggleGroupHarness()
    await group.read('type').should.equal('single')
    await group.read('value').should.eql(['all'])
    await group.toggle('missed')
    await group.read('value').should.eql(['missed'])
    await a11yAudit()
  })
})

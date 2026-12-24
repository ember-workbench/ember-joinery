import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabsHarness } from '@ember-joinery/test-support'
import TabsVertical from 'docs-app/examples/tabs-vertical'

module('Example | tabs-vertical', function (hooks) {
  setupRenderingTest(hooks)

  test('the tabs stack, and up and down move between them', async function () {
    await render(<template><TabsVertical /></template>)
    const tabs = new TabsHarness()
    await tabs.read('orientation').should.equal('vertical')
    await tabs.styleOf('list', 'flex-direction').should.equal('column')
    await tabs.read('selected').should.equal('account')

    await tabs.focus('account')
    await tabs.press('ArrowDown')
    await tabs.read('selected').should.equal('password')
    await tabs.press('ArrowDown')
    await tabs.read('selected').should.equal('notifications')
    await tabs.press('ArrowDown')
    // and round to the first
    await tabs.read('selected').should.equal('account')
    await a11yAudit()
  })
})

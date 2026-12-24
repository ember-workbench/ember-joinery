import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabsHarness } from '@ember-joinery/test-support'
import TabsLine from 'docs-app/examples/tabs-line'

module('Example | tabs-line', function (hooks) {
  setupRenderingTest(hooks)

  test('a line under the selected tab, and the arrows move it', async function () {
    await render(<template><TabsLine /></template>)
    const tabs = new TabsHarness()
    await tabs.read('variant').should.equal('line')
    await tabs.read('tabValues').should.eql(['overview', 'analytics', 'reports'])
    await tabs.read('selected').should.equal('overview')
    await tabs.styleOf('list', 'background-color').should.equal('rgba(0, 0, 0, 0)')

    await tabs.focus('overview')
    await tabs.press('ArrowRight')
    // focus selects, as the arrows move it
    await tabs.read('selected').should.equal('analytics')
    await tabs.select('reports')
    await tabs.read('selected').should.equal('reports')
    await a11yAudit()
  })
})

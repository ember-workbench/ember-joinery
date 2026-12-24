import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabsHarness } from '@ember-joinery/test-support'
import TabsHeadless from 'docs-app/examples/tabs-headless'

module('Example | tabs-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('the arrows move focus, and Enter selects', async function () {
    await render(<template><TabsHeadless /></template>)
    const tabs = new TabsHarness()
    await tabs.read('listLabel').should.equal('Install with your package manager')
    await tabs.read('panelText').should.equal('npm add @ember-joinery/primitives')

    await tabs.focus('npm')
    await tabs.press('ArrowRight')
    await tabs.read('focused').should.equal('pnpm')
    // manual: focus alone selects nothing
    await tabs.read('selected').should.equal('npm')
    await tabs.press('Enter')
    await tabs.read('panelText').should.equal('pnpm add @ember-joinery/primitives')
    await a11yAudit()
  })
})

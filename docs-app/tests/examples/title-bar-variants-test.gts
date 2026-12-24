import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TitleBarHarness, ToolbarHarness, the } from '@ember-joinery/test-support'
import TitleBarVariants from 'docs-app/examples/title-bar-variants'

module('Example | title-bar-variants', function (hooks) {
  setupRenderingTest(hooks)

  test('unified, unified compact, and expanded with a toolbar row', async function () {
    await render(<template><TitleBarVariants /></template>)
    const unified = new TitleBarHarness('unified')
    const compact = new TitleBarHarness('compact')
    const expanded = new TitleBarHarness('expanded')

    await unified.read('variant').should.equal('unified')
    await compact.read('variant').should.equal('unified-compact')
    await expanded.read('variant').should.equal('expanded')
    // the compact bar is shorter
    await the(compact.element.offsetHeight < unified.element.offsetHeight).should.be.true()
    // the expanded bar has two rows
    await the(expanded.element.offsetHeight > unified.element.offsetHeight).should.be.true()
    await expanded.find(ToolbarHarness).read('labels').should.eql(['New', 'Open', 'Save'])
    await a11yAudit()
  })
})

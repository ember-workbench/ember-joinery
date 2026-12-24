import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToolbarHarness } from '@ember-joinery/test-support'
import ToolbarVertical from 'docs-app/examples/toolbar-vertical'

module('Example | toolbar-vertical', function (hooks) {
  setupRenderingTest(hooks)

  test('a column of tools, which the up and down arrows move along', async function () {
    await render(<template><ToolbarVertical /></template>)
    const toolbar = new ToolbarHarness()
    await toolbar.read('orientation').should.equal('vertical')
    await toolbar.read('labels').should.eql(['Select', 'Pan', 'Draw', 'Rectangle'])
    await toolbar.focus()
    await toolbar.press('ArrowDown')
    await toolbar.read('focusedLabel').should.equal('Pan')
    await toolbar.press('ArrowUp')
    await toolbar.press('ArrowUp')
    // it wraps round
    await toolbar.read('focusedLabel').should.equal('Rectangle')
    await a11yAudit()
  })
})

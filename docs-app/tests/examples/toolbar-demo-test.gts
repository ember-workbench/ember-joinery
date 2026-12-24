import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToolbarHarness, the } from '@ember-joinery/test-support'
import ToolbarDemo from 'docs-app/examples/toolbar-demo'

module('Example | toolbar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('two groups, a separator and an action, with one tab stop', async function () {
    await render(<template><ToolbarDemo /></template>)
    const toolbar = new ToolbarHarness()
    await toolbar.read('label').should.equal('Text formatting')
    await toolbar
      .read('labels')
      .should.eql(['Undo', 'Redo', 'Bold', 'Italic', 'Underline', 'Share'])
    await the(toolbar.groups.map(group => group.getAttribute('aria-label'))).should.eql([
      'History',
      'Style',
    ])
    await toolbar.read('separators').should.have.length(1)

    await toolbar.focus()
    await toolbar.read('focusedLabel').should.equal('Undo')
    await toolbar.press('ArrowRight')
    // the arrows skip the disabled Redo
    await toolbar.read('focusedLabel').should.equal('Bold')
    await toolbar.press('End')
    await toolbar.read('focusedLabel').should.equal('Share')
    await a11yAudit()
  })
})

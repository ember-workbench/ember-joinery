import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'
import RichTextEditorToolbar from 'docs-app/examples/rich-text-editor-toolbar'

module('Example | rich-text-editor-toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('the toolbar in the template, with a button of its own between the tools', async function () {
    await render(<template><RichTextEditorToolbar /></template>)
    const notes = new RichTextEditorHarness('notes')

    // the template order, with the app's button between the marks and the history
    await notes
      .read('tools')
      .should.eql(['block-type', 'bold', 'italic', 'underline', 'Clear formatting', 'undo', 'redo'])
    await notes.read('separators').should.equal(3)

    // the arrow keys reach the app's button, as any control of the toolbar
    await notes.focusTool('underline')
    await notes.pressKey('ArrowRight')
    await notes.read('focusedTool').should.equal('Clear formatting')
    await notes.read('tabStop').should.equal('Clear formatting')

    await notes.selectAll()
    await notes.press('Clear formatting')
    await notes.read('html').should.equal('<p>Notes</p><p>Ship the toolbar on Friday.</p>')
    await a11yAudit()
  })
})

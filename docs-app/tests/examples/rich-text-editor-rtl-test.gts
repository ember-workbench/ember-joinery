import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'
import RichTextEditorRtl from 'docs-app/examples/rich-text-editor-rtl'

module('Example | rich-text-editor-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, in Arabic: the toolbar runs from the right and its arrows flip', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><RichTextEditorRtl /></DirectionProvider>
      </template>,
    )
    const notes = new RichTextEditorHarness('notes')
    await notes.read('toolbarLabel').should.equal('التنسيق')
    await notes.read('toolLabel', 'bold').should.equal('غامق')
    await notes.read('label').should.equal('الملاحظات')
    await notes.styleOf('content', 'direction').should.equal('rtl')

    const bold = await notes.boxOf(notes.tool('bold'))
    const italic = await notes.boxOf(notes.tool('italic'))
    // italic comes after bold, to its left
    await the(italic.right <= bold.left).should.be.true()

    await notes.focusTool('bold')
    await notes.pressKey('ArrowLeft')
    // the left arrow moves on
    await notes.read('focusedTool').should.equal('italic')

    await notes.moveCursor('start')
    await notes.read('blockType').should.equal('عنوان 2')
    await a11yAudit()
  })
})

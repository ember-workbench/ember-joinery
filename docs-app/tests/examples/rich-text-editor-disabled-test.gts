import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'
import RichTextEditorDisabled from 'docs-app/examples/rich-text-editor-disabled'

module('Example | rich-text-editor-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('read-only shows the document without a toolbar; disabled dims it all', async function () {
    await render(<template><RichTextEditorDisabled /></template>)
    const notice = new RichTextEditorHarness('notice')
    await notice.read('isReadonly').should.be.true()
    await notice.read('isEditable').should.be.false()
    await notice.read('toolbar').should.be.null()
    await notice
      .read('text')
      .should.equal('The office is closed on Friday. Deliveries resume on Monday.')

    const draft = new RichTextEditorHarness('draft')
    await draft.read('isDisabled').should.be.true()
    await draft.read('isEditable').should.be.false()
    await the(draft.tools.every(tool => draft.isToolDisabled(tool))).should.be.true()
    await draft.read('label').should.equal('Draft')
    await a11yAudit()
  })
})

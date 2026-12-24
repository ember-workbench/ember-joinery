import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, InputHarness } from '@ember-joinery/test-support'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'
import RichTextEditorDemo from 'docs-app/examples/rich-text-editor-demo'

module('Example | rich-text-editor-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('formats with the toolbar and stores HTML', async function () {
    await render(<template><RichTextEditorDemo /></template>)
    const title = new InputHarness()
    const body = new RichTextEditorHarness('body')

    await title.read('value').should.equal('Release notes')
    // its FieldLabel names it
    await body.read('label').should.equal('Body')
    await body
      .read('description')
      .should.equal('Markdown shortcuts work too: ## for a heading, - for a list')
    await new FieldHarness({ index: 1 }).read('label').should.equal('Body')
    await body.moveCursor('start')
    await body.read('blockType').should.equal('Heading 2')

    await body.setContent('<p>Shipping today</p>')
    await body.selectAll()
    await body.press('bold')
    await body.read('isActive', 'bold').should.be.true()
    await body.read('html').should.equal('<p><strong>Shipping today</strong></p>')

    await body.press('undo')
    await body.read('html').should.equal('<p>Shipping today</p>')
    await a11yAudit()
  })
})

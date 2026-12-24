import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, FieldHarness } from '@ember-joinery/test-support'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'
import RichTextEditorJson from 'docs-app/examples/rich-text-editor-json'

module('Example | rich-text-editor-json', function (hooks) {
  setupRenderingTest(hooks)

  test('a trimmed toolbar, storing JSON, that needs some text', async function () {
    await render(<template><RichTextEditorJson /></template>)
    const comment = new RichTextEditorHarness('comment')
    const field = new FieldHarness()
    const post = new ButtonHarness('post')

    await comment.read('tools').should.eql(['bold', 'italic', 'bullet-list'])
    await comment.read('placeholder').should.equal('Leave a comment')
    await post.click()
    await field.read('error').should.equal('Write a comment first')
    await comment.read('isInvalid').should.be.true()
    await comment.read('description').should.equal('Write a comment first')

    await comment.typeText('Looks good')
    // the error goes as soon as there is text
    await field.read('error').should.equal('')
    await comment.read('isInvalid').should.be.false()
    await comment.read('json').should.eql({
      type: 'doc',
      content: [{ type: 'paragraph', content: [{ type: 'text', text: 'Looks good' }] }],
    })

    await post.click()
    // posting empties the box
    await comment.read('isEmpty').should.be.true()
    await a11yAudit()
  })
})

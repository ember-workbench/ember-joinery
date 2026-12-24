import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, InputGroupHarness, the } from '@ember-joinery/test-support'
import InputGroupTextareaExample from 'docs-app/examples/input-group-textarea'

module('Example | input-group-textarea', function (hooks) {
  setupRenderingTest(hooks)

  test('a code editor: a file header above the textarea and a status bar below', async function () {
    await render(<template><InputGroupTextareaExample /></template>)
    const editor = new InputGroupHarness()
    await editor.tagNameOf('control').should.equal('textarea')
    await editor.attributeOf('control', 'id').should.equal('textarea-code-32')
    await editor.read('aligns').should.eql(['block-end', 'block-start'])
    const header = await editor.boxOf(editor.addon('block-start'))
    const footer = await editor.boxOf(editor.addon('block-end'))
    const box = await editor.boxOf('control')
    // header, textarea, footer
    await the(header.bottom <= box.top && box.bottom <= footer.top).should.be.true()
    // min-h-[200px]
    await editor.styleOf('control', 'min-height').should.equal('200px')
    await editor.read('texts').should.eql(['Line 1, Column 1', 'script.js'])

    const [run, refresh, copy] = ButtonHarness.findAll()
    await run!.read('label').should.equal('Run')
    await run!.read('variant').should.equal('default')
    await refresh!.read('label').should.equal('Refresh')
    await copy!.read('label').should.equal('Copy')
    // icon-xs
    await copy!.styleOf('element', 'width').should.equal('24px')

    await editor.fillIn("console.log('hi')")
    await editor.read('value').should.equal("console.log('hi')")
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  FieldGroupHarness,
  InputGroupHarness,
  the,
} from '@ember-joinery/test-support'
import InputGroupBlockStart from 'docs-app/examples/input-group-block-start'

module('Example | input-group-block-start', function (hooks) {
  setupRenderingTest(hooks)

  test('a header above an input, and a file header above a textarea', async function () {
    await render(<template><InputGroupBlockStart /></template>)
    const [inputField, textareaField] = new FieldGroupHarness().fields
    const input = inputField!.find(InputGroupHarness)
    const textarea = textareaField!.find(InputGroupHarness)

    await input.read('label').should.equal('Input')
    await inputField!.read('description').should.equal('Header positioned above the input.')
    await input.read('aligns').should.eql(['block-start'])
    await input.read('texts').should.eql(['Full Name'])
    // the header is above the input
    await the(
      (await input.boxOf(input.addon('block-start'))).bottom <= (await input.boxOf('control')).top,
    ).should.be.true()
    // h-auto: it grows to hold both
    await the(input.element.offsetHeight > input.control.offsetHeight).should.be.true()

    await textarea.tagNameOf('control').should.equal('textarea')
    await textarea.read('label').should.equal('Textarea')
    await textareaField!.read('description').should.equal('Header positioned above the textarea.')
    await textarea.read('texts').should.eql(['script.js'])
    // the file icon and the copy icon
    await textarea.read('icons').should.have.length(2)
    const copy = textarea.find(ButtonHarness)
    // named by its sr-only text
    await copy.read('label').should.equal('Copy')
    await copy.read('size').should.equal('icon-xs')
    const header = await textarea.boxOf(textarea.addon('block-start'))
    const button = await copy.boxOf()
    // ml-auto: the copy button goes to the end
    await the(header.right - button.right < 16).should.be.true()
    await the(button.left - header.left > header.width / 2).should.be.true()
    // the header is above the textarea
    await the(
      (await textarea.boxOf(textarea.addon('block-start'))).bottom <=
        (await textarea.boxOf('control')).top,
    ).should.be.true()
    await textarea.fillIn("console.log('hi')")
    await textarea.read('value').should.equal("console.log('hi')")
    await a11yAudit()
  })
})

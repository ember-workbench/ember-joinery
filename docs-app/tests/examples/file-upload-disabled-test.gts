import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FileUploadHarness } from '@ember-joinery/file-upload/test-support'
import FileUploadDisabled from 'docs-app/examples/file-upload-disabled'

module('Example | file-upload-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('takes no files and removes none', async function () {
    await render(<template><FileUploadDisabled /></template>)
    const contract = new FileUploadHarness('contract')

    await contract.read('isDisabled').should.be.true()
    await contract.read('text').should.equal('Uploads are closed The contract has been signed')
    await contract.file('signed-contract.pdf').read('canRemove').should.be.false()
    await contract.drop(new File(['…'], 'draft.pdf', { type: 'application/pdf' }))
    await contract.read('files').should.eql(['signed-contract.pdf'])
    await a11yAudit()
  })
})

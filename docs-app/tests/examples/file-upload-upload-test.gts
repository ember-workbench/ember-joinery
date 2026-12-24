import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FileUploadHarness } from '@ember-joinery/file-upload/test-support'
import FileUploadUpload from 'docs-app/examples/file-upload-upload'

module('Example | file-upload-upload', function (hooks) {
  setupRenderingTest(hooks)

  test('uploads as files are chosen, and keeps the results', async function () {
    await render(<template><FileUploadUpload /></template>)
    const attachments = new FileUploadHarness('attachments')

    const notes = new File(['minutes'], 'notes.txt', { type: 'text/plain' })
    const huge = new File([new Uint8Array(2_000_000)], 'huge.mov', { type: 'video/quicktime' })
    await attachments.select(notes, huge)
    await attachments.read('uploading').should.eql(['notes.txt', 'huge.mov'])
    await attachments.read('isUploading').should.be.true()
    await attachments
      .file('notes.txt')
      .progressBar.read('label')
      .should.equal('Uploading notes.txt')
    await a11yAudit()

    await attachments.waitForUploads()
    // listed as what the upload resolved to
    await attachments.read('files').should.eql(['notes.txt'])
    await attachments.read('failed').should.eql(['huge.mov'])
    await attachments
      .file('huge.mov')
      .read('details')
      .should.equal('Too large for this demo (1 MB at most)')

    await attachments.remove('huge.mov')
    await attachments.read('failed').should.eql([])
    await attachments.read('files').should.eql(['notes.txt'])
    await a11yAudit()
  })
})

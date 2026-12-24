import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FileUploadHarness } from '@ember-joinery/file-upload/test-support'
import FileUploadDemo from 'docs-app/examples/file-upload-demo'

module('Example | file-upload-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('choose, drop and remove files', async function () {
    await render(<template><FileUploadDemo /></template>)
    const resume = new FileUploadHarness('resume')
    const samples = new FileUploadHarness('samples')

    await resume.read('files').should.eql(['ada-lovelace-cv.pdf'])
    await resume.file('ada-lovelace-cv.pdf').read('details').should.equal('PDF · 184.3 kB')
    await resume.read('isMultiple').should.be.false()
    await resume.read('accept').should.equal('.pdf')
    await resume.select(new File(['%PDF'], 'cv-2026.pdf', { type: 'application/pdf' }))
    // one file: a new choice replaces it
    await resume.read('files').should.eql(['cv-2026.pdf'])

    // a picture previews itself
    await samples.file('analytical-engine.svg').read('hasPreview').should.be.true()
    await samples.file('note-g.pdf').read('hasPreview').should.be.false()
    const sketch = new File(['<svg/>'], 'sketch.svg', { type: 'image/svg+xml' })
    const notes = new File(['…'], 'notes.txt', { type: 'text/plain' })
    await samples.drop(sketch, notes)
    await samples.read('files').should.eql(['analytical-engine.svg', 'note-g.pdf', 'sketch.svg'])
    await samples.read('rejected').should.equal('Not an accepted type: notes.txt')

    await samples.remove('note-g.pdf')
    await samples.read('files').should.eql(['analytical-engine.svg', 'sketch.svg'])
    await a11yAudit()
  })
})

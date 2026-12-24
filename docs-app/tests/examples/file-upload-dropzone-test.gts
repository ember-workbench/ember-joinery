import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FileUploadHarness } from '@ember-joinery/file-upload/test-support'
import FileUploadDropzone from 'docs-app/examples/file-upload-dropzone'

module('Example | file-upload-dropzone', function (hooks) {
  setupRenderingTest(hooks)

  test('a zone of its own, and previews of the photos', async function () {
    await render(<template><FileUploadDropzone /></template>)
    const photos = new FileUploadHarness('photos')

    await photos.read('text').should.equal('Drag photos here PNG, JPG or SVG Browse photos')
    await photos.read('files').should.eql(['dawn.svg', 'dusk.svg'])
    // each photo previews itself
    await the(photos.items.every(item => item.hasPreview)).should.be.true()
    await photos.textOf().should.include('Chosen: 2')

    const photo = new File(['<svg/>'], 'noon.svg', { type: 'image/svg+xml' })
    await photos.drag(photo)
    await photos.read('text').should.equal('Drop your photos PNG, JPG or SVG Browse photos')
    await photos.drop(photo)
    await photos.read('files').should.eql(['dawn.svg', 'dusk.svg', 'noon.svg'])
    await photos.textOf().should.include('Chosen: 3')
    await a11yAudit()
  })
})

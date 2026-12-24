import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, triggerEvent } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ImageEditorHarness } from '@ember-joinery/test-support'
import ImageEditorFile from 'docs-app/examples/image-editor-file'

/** A 300 × 200 grey PNG, as a file the user chose. */
async function photoFile(): Promise<File> {
  const canvas = document.createElement('canvas')
  canvas.width = 300
  canvas.height = 200
  const context = canvas.getContext('2d')!
  context.fillStyle = '#888888'
  context.fillRect(0, 0, 300, 200)
  const blob = await new Promise<Blob>(resolve => canvas.toBlob(b => resolve(b!), 'image/png'))
  return new File([blob], 'holiday.png', { type: 'image/png' })
}

module('Example | image-editor-file', function (hooks) {
  setupRenderingTest(hooks)

  test('a chosen file opens in the editor, and saves as a JPEG', async function (assert) {
    await render(<template><ImageEditorFile /></template>)
    const editor = new ImageEditorHarness('upload')
    assert.false(editor.exists, 'no editor before a file')
    await triggerEvent('#photo-file', 'change', { files: [await photoFile()] })
    await editor.waitForImage()
    assert.deepEqual(editor.imageSize, { width: 300, height: 200 })
    await editor.chooseTool('text')
    await editor.clickAt([150, 100])
    await editor.setMarkText('Beach')
    assert.deepEqual(editor.markNames, ['Text 1'])
    await editor.save()
    assert.dom('[data-test-saved]').hasText('Saved holiday.png as image/jpeg.')
    await a11yAudit()
  })
})

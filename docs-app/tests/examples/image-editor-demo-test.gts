import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ImageEditorHarness } from '@ember-joinery/test-support'
import ImageEditorDemo from 'docs-app/examples/image-editor-demo'

module('Example | image-editor-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('crop to a square, turn it, add an arrow, and save a PNG', async function (assert) {
    await render(<template><ImageEditorDemo /></template>)
    const editor = new ImageEditorHarness('photo')
    await editor.waitForImage()
    assert.deepEqual(editor.imageSize, { width: 640, height: 420 })
    await editor.setRatio('1:1')
    await editor.setCrop({ width: 300 })
    assert.deepEqual(editor.crop, { x: 110, y: 0, width: 300, height: 300 })
    await editor.rotateRight()
    assert.deepEqual(editor.imageSize, { width: 420, height: 640 })
    await editor.addArrow()
    assert.deepEqual(editor.markNames, ['Arrow 1'])
    await editor.setBrightness(10)
    await editor.save()
    assert.dom('[data-test-saved]').hasText(/^Saved image\/png, \d+ bytes\.$/)
    await a11yAudit()
  })
})

import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ImageEditorHarness } from '@ember-joinery/test-support'
import ImageEditorRtl from 'docs-app/examples/image-editor-rtl'

module('Example | image-editor-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left: the tools start on the right, and the arrows follow the text', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><ImageEditorRtl /></DirectionProvider>
      </template>,
    )
    const editor = new ImageEditorHarness('photo')
    await editor.waitForImage()
    assert.strictEqual(editor.label, 'محرر الصور')
    const crop = editor.toolButton('crop').getBoundingClientRect()
    const draw = editor.toolButton('draw').getBoundingClientRect()
    assert.true(crop.left > draw.left, 'the first tool is on the right')
    await editor.toolbar.focus()
    await editor.toolbar.press('ArrowLeft')
    assert.strictEqual(editor.toolbar.focusedLabel, 'Draw')
    await a11yAudit()
  })
})

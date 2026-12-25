import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ImageEditor } from '@ember-joinery/ember'
import {
  ImageEditorHarness,
  pressKey,
  pseudoTranslator,
  setupTranslator,
} from '@ember-joinery/test-support'

/** A 400 × 300 picture: a blue sky over green ground, with a yellow sun at the top left. */
async function picture(width = 400, height = 300): Promise<Blob> {
  const canvas = document.createElement('canvas')
  canvas.width = width
  canvas.height = height
  const context = canvas.getContext('2d')!
  context.fillStyle = '#38bdf8'
  context.fillRect(0, 0, width, height)
  context.fillStyle = '#16a34a'
  context.fillRect(0, height * 0.6, width, height * 0.4)
  context.fillStyle = '#facc15'
  context.beginPath()
  context.arc(width * 0.2, height * 0.25, height * 0.12, 0, Math.PI * 2)
  context.fill()
  return new Promise(resolve => canvas.toBlob(blob => resolve(blob!), 'image/png'))
}

/** The width, the height and the colour of the middle pixel of an image file. */
async function inspect(blob: Blob): Promise<{ width: number; height: number; middle: number[] }> {
  const bitmap = await createImageBitmap(blob)
  const canvas = document.createElement('canvas')
  canvas.width = bitmap.width
  canvas.height = bitmap.height
  const context = canvas.getContext('2d')!
  context.drawImage(bitmap, 0, 0)
  const data = context.getImageData(
    Math.floor(bitmap.width / 2),
    Math.floor(bitmap.height / 2),
    1,
    1,
  )
  return { width: bitmap.width, height: bitmap.height, middle: [...data.data] }
}

/** The colour of one pixel of the editor's canvas: the whole oriented image, before the crop. */
function pixelAt(editor: ImageEditorHarness, x: number, y: number): number[] {
  return [...editor.canvas.getContext('2d')!.getImageData(x, y, 1, 1).data]
}

module('Integration | components | image-editor', function (hooks) {
  setupRenderingTest(hooks)

  test('it loads the image and shows its tools, the crop and the panel', async function (assert) {
    const photo = await picture()
    await render(<template><ImageEditor @src={{photo}} @name="photo" class="mine" /></template>)
    const editor = new ImageEditorHarness('photo')
    await editor.waitForImage()
    assert
      .dom(editor.element)
      .hasClass('jn-image-editor')
      .hasClass('mine')
      .hasAttribute('role', 'region')
      .hasAttribute('data-slot', 'image-editor')
    assert.strictEqual(editor.state, 'ready')
    assert.strictEqual(editor.label, 'Image editor')
    assert.deepEqual(editor.imageSize, { width: 400, height: 300 })
    assert
      .dom(editor.canvas)
      .hasAttribute('role', 'img')
      .hasAttribute('aria-label', 'The image you edit')
    assert.deepEqual(
      editor.crop,
      { x: 0, y: 0, width: 400, height: 300 },
      'the crop is the whole image',
    )
    assert.strictEqual(editor.ratio, 'free')
    assert.strictEqual(editor.toolbar.label, 'Edit tools')
    assert.deepEqual(editor.toolbar.labels, [
      'Crop',
      'Draw',
      'Arrow',
      'Text',
      'Rotate left',
      'Rotate right',
      'Flip horizontally',
      'Flip vertically',
      'Undo',
      'Redo',
      'Reset',
      'Save',
    ])
    assert.strictEqual(editor.tool, 'crop')
    assert.deepEqual(editor.handleLabels, [
      'Move the crop box',
      'Top left corner of the crop',
      'Top edge of the crop',
      'Top right corner of the crop',
      'Right edge of the crop',
      'Bottom right corner of the crop',
      'Bottom edge of the crop',
      'Bottom left corner of the crop',
      'Left edge of the crop',
    ])
    assert.false(editor.isEnabled('undo'), 'nothing to undo yet')
    assert.false(editor.isEnabled('reset'), 'nothing to reset yet')
    assert.deepEqual(
      pixelAt(editor, 80, 75).slice(0, 3),
      [250, 204, 21],
      'the canvas shows the sun',
    )
    assert.true(editor.view.zoom < 1.01, `the view fits the image (${editor.view.zoom})`)
    await a11yAudit()
  })

  test('it shows a message when the image does not load', async function (assert) {
    const broken = new Blob(['not an image'], { type: 'image/png' })
    await render(<template><ImageEditor @src={{broken}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    assert.strictEqual(editor.state, 'error')
    assert.dom(editor.part('error')).hasText('The image could not be loaded.')
    await a11yAudit()
  })

  test('the keyboard pattern: the toolbar has one tab stop, and arrow keys move a focused handle', async function (assert) {
    const photo = await picture()
    await render(<template><ImageEditor @src={{photo}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    const toolbar = editor.toolbar
    await toolbar.focus()
    assert.strictEqual(toolbar.focusedLabel, 'Crop')
    await toolbar.press('ArrowRight')
    assert.strictEqual(toolbar.focusedLabel, 'Draw')
    await toolbar.press('End')
    assert.strictEqual(toolbar.focusedLabel, 'Save')
    await toolbar.press('Home')
    await toolbar.press('ArrowLeft')
    assert.strictEqual(toolbar.focusedLabel, 'Save', 'it wraps round')
    await toolbar.press('ArrowLeft')
    assert.strictEqual(toolbar.focusedLabel, 'Reset', 'a button that cannot act keeps its place')

    const view = editor.view.state
    assert.true(await editor.pressOnHandle('se', 'ArrowLeft'), 'the handle uses the key')
    assert.deepEqual(editor.crop, { x: 0, y: 0, width: 399, height: 300 })
    await editor.pressOnHandle('se', 'ArrowUp', { shiftKey: true })
    assert.deepEqual(editor.crop, { x: 0, y: 0, width: 399, height: 290 }, 'Shift moves 10 pixels')
    await editor.pressOnHandle('nw', 'ArrowRight', { shiftKey: true })
    assert.deepEqual(editor.crop, { x: 10, y: 0, width: 389, height: 290 })
    await editor.pressOnHandle('move', 'ArrowDown', { shiftKey: true })
    assert.deepEqual(editor.crop, { x: 10, y: 10, width: 389, height: 290 }, 'the box moves')
    await editor.pressOnHandle('move', 'ArrowDown')
    assert.deepEqual(editor.crop, { x: 10, y: 10, width: 389, height: 290 }, 'it stops at the edge')
    assert.deepEqual(editor.view.state, view, 'the view does not pan')
    assert.strictEqual(editor.announcement, 'Crop 389 by 290 at 10, 10')

    await editor.undo()
    assert.deepEqual(
      editor.crop,
      { x: 10, y: 0, width: 389, height: 290 },
      'a run of keys on one handle undoes as one step',
    )
    await a11yAudit()
  })

  test('crop: the number fields, and a fixed ratio', async function (assert) {
    const photo = await picture()
    await render(<template><ImageEditor @src={{photo}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    await editor.setCrop({ x: 50, y: 20, width: 200, height: 100 })
    assert.deepEqual(editor.crop, { x: 50, y: 20, width: 200, height: 100 })
    assert.strictEqual(editor.announcement, 'Crop 200 by 100 at 50, 20')
    await editor.setCrop({ width: 1000 })
    assert.deepEqual(
      editor.crop,
      { x: 0, y: 20, width: 400, height: 100 },
      'it stays inside the image',
    )

    await editor.setRatio('1:1')
    assert.strictEqual(editor.ratio, '1:1')
    assert.deepEqual(
      editor.crop,
      { x: 150, y: 20, width: 100, height: 100 },
      'the largest square, centred',
    )
    await editor.setCrop({ width: 200 })
    assert.deepEqual(
      editor.crop,
      { x: 150, y: 20, width: 200, height: 200 },
      'a width of 200 gives a height of 200',
    )
    await editor.setCrop({ height: 120 })
    assert.deepEqual(editor.crop, { x: 150, y: 20, width: 120, height: 120 })
    await editor.setCrop({ width: 500 })
    assert.deepEqual(
      editor.crop,
      { x: 100, y: 0, width: 300, height: 300 },
      'it shrinks to fit, square',
    )

    await editor.setRatio('16:9')
    assert.deepEqual(editor.crop, { x: 100, y: 66, width: 300, height: 169 })
    await editor.setRatio('4:3')
    const { width, height } = editor.crop
    assert.true(Math.abs(width / height - 4 / 3) < 0.01, `about 4:3 (${width} × ${height})`)
    await a11yAudit()
  })

  test('crop: drag a handle or the box', async function (assert) {
    const photo = await picture()
    await render(<template><ImageEditor @src={{photo}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    await editor.dragHandle('se', -100, -50)
    assert.deepEqual(editor.crop, { x: 0, y: 0, width: 300, height: 250 })
    await editor.dragHandle('move', 60, 30)
    assert.deepEqual(editor.crop, { x: 60, y: 30, width: 300, height: 250 })
    await editor.dragHandle('w', 40, 0)
    assert.deepEqual(editor.crop, { x: 100, y: 30, width: 260, height: 250 })
    await editor.undo()
    assert.deepEqual(
      editor.crop,
      { x: 60, y: 30, width: 300, height: 250 },
      'each drag undoes as one step',
    )
    await a11yAudit()
  })

  test('rotate and flip move the image, the crop and the marks together', async function (assert) {
    const photo = await picture()
    await render(<template><ImageEditor @src={{photo}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    await editor.setCrop({ x: 10, y: 20, width: 100, height: 50 })
    await editor.rotateRight()
    assert.deepEqual(editor.imageSize, { width: 300, height: 400 })
    assert.deepEqual(editor.crop, { x: 230, y: 10, width: 50, height: 100 })
    assert.strictEqual(editor.announcement, 'Rotated right')
    assert.deepEqual(
      pixelAt(editor, 225, 80).slice(0, 3),
      [250, 204, 21],
      'the sun is at the top right',
    )
    await editor.rotateLeft()
    assert.deepEqual(editor.imageSize, { width: 400, height: 300 })
    assert.deepEqual(editor.crop, { x: 10, y: 20, width: 100, height: 50 })
    await editor.flipHorizontal()
    assert.deepEqual(editor.crop, { x: 290, y: 20, width: 100, height: 50 })
    assert.deepEqual(
      pixelAt(editor, 320, 75).slice(0, 3),
      [250, 204, 21],
      'the sun is on the right',
    )
    assert.strictEqual(editor.announcement, 'Flipped horizontally')
    await editor.flipVertical()
    assert.deepEqual(editor.crop, { x: 290, y: 230, width: 100, height: 50 })
    assert.deepEqual(
      pixelAt(editor, 320, 225).slice(0, 3),
      [250, 204, 21],
      'the sun is at the bottom right',
    )
    assert.strictEqual(editor.announcement, 'Flipped vertically')
    await a11yAudit()
  })

  test('annotate without a drag: add an arrow and a text, move them with keys and fields, delete them', async function (assert) {
    const photo = await picture()
    await render(<template><ImageEditor @src={{photo}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    assert.dom(editor.part('marks')).includesText('No marks yet.')

    await editor.addArrow()
    assert.deepEqual(editor.markNames, ['Arrow 1'])
    assert.strictEqual(editor.selectedMark, 'Arrow 1')
    assert.strictEqual(editor.tool, 'arrow', 'the arrow tool goes on')
    assert.strictEqual(editor.announcement, 'Added Arrow 1')
    // An arrow 75 pixels long (a quarter of the short side), across the middle.
    assert.deepEqual(editor.markPosition, [163, 200 - 50])
    assert.dom(editor.markBox).hasAttribute('aria-label', 'Move Arrow 1')

    assert.true(await editor.pressOnMark('ArrowRight'))
    assert.deepEqual(editor.markPosition, [164, 150])
    await editor.pressOnMark('ArrowDown', { shiftKey: true })
    assert.deepEqual(editor.markPosition, [164, 160])
    assert.strictEqual(editor.announcement, 'Arrow 1 at 164, 160')
    await editor.moveMarkTo(20, 30)
    assert.deepEqual(editor.markPosition, [20, 30])

    await editor.addText('Hello')
    assert.deepEqual(editor.markNames, ['Arrow 1', 'Text 1'])
    assert.strictEqual(editor.selectedMark, 'Text 1')
    assert.strictEqual(editor.markText, 'Hello')
    assert.dom(editor.part('mark-text')).isFocused('the text field takes focus first')

    await editor.selectMark('Arrow 1')
    assert.strictEqual(editor.selectedMark, 'Arrow 1')
    assert.strictEqual(editor.markText, null, 'an arrow has no text')
    await editor.pressOnMark('Delete')
    assert.deepEqual(editor.markNames, ['Text 1'])
    assert.strictEqual(editor.announcement, 'Deleted Arrow 1')
    await editor.deleteMark('Text 1')
    assert.deepEqual(editor.markNames, [])
    await editor.undo()
    assert.deepEqual(editor.markNames, ['Text 1'], 'undo brings it back')
    await a11yAudit()
  })

  test('annotate with the pointer: a click adds a mark, a drag draws it or moves it', async function (assert) {
    const photo = await picture()
    await render(<template><ImageEditor @src={{photo}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()

    await editor.chooseTool('draw')
    assert.strictEqual(editor.tool, 'draw')
    assert.dom(editor.toolButton('draw')).hasAttribute('aria-pressed', 'true')
    assert.strictEqual(editor.handle('se'), null, 'no crop handles outside the crop tool')
    await editor.clickAt([100, 100])
    await editor.clickAt([150, 120])
    assert.deepEqual(editor.markNames, ['Drawing 1'], 'each click adds a point to the line')
    assert.deepEqual(editor.markPosition, [100, 100])

    await editor.dragOnImage([200, 200], [220, 210], [260, 240])
    assert.deepEqual(editor.markNames, ['Drawing 1', 'Drawing 2'], 'a drag draws a new line')

    await editor.chooseTool('arrow')
    await editor.dragOnImage([300, 50], [350, 100])
    assert.deepEqual(editor.markNames, ['Drawing 1', 'Drawing 2', 'Arrow 1'])
    assert.deepEqual(editor.markPosition, [300, 50])
    await editor.clickAt([60, 250])
    assert.deepEqual(editor.markNames, ['Drawing 1', 'Drawing 2', 'Arrow 1', 'Arrow 2'])

    await editor.chooseTool('text')
    await editor.clickAt([200, 40])
    assert.strictEqual(editor.selectedMark, 'Text 1')
    assert.strictEqual(editor.markText, 'Text')
    await editor.setMarkText('Sun')
    assert.strictEqual(editor.markText, 'Sun')

    await editor.selectMark('Arrow 1')
    await editor.dragMark(-100, 20)
    assert.deepEqual(editor.markPosition, [200, 70], 'a drag on the selected mark moves it')
    await a11yAudit()
  })

  test('a drag keeps each point, follows the pointer back, and takes a mark by its box', async function (assert) {
    const photo = await picture()
    await render(<template><ImageEditor @src={{photo}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()

    await editor.chooseTool('draw')
    await editor.dragOnImage([100, 200], [200, 60], [120, 210])
    assert.deepEqual(editor.markPosition, [100, 60], 'the line goes over its middle point')
    await editor.dragMark(20, 30)
    assert.deepEqual(editor.markNames, ['Drawing 1'], 'on its box, the draw tool moves the mark')
    assert.deepEqual(editor.markPosition, [120, 90])
    assert.true(editor.announcement.includes('Drawing 1'), editor.announcement)
    assert.true(editor.announcement.includes('120'), editor.announcement)

    await editor.chooseTool('arrow')
    await editor.dragOnImage([300, 250], [260, 250], [299, 250])
    assert.deepEqual(editor.markPosition, [299, 250], 'back at its start, a drag is still a drag')

    await editor.clickAt([120, 230])
    assert.strictEqual(editor.selectedMark, 'Drawing 1', 'a press on another mark selects it')
    assert.deepEqual(editor.markNames, ['Drawing 1', 'Arrow 1'])
  })

  test('filters: brightness and contrast are sliders', async function (assert) {
    const photo = await picture()
    await render(<template><ImageEditor @src={{photo}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    assert.deepEqual(editor.brightnessSlider.labels, ['Brightness'])
    assert.deepEqual(editor.contrastSlider.labels, ['Contrast'])
    assert.deepEqual([editor.brightnessSlider.min, editor.brightnessSlider.max], [-100, 100])
    const before = pixelAt(editor, 200, 50)
    await editor.setBrightness(-50)
    assert.strictEqual(editor.brightness, -50)
    const after = pixelAt(editor, 200, 50)
    assert.true(after[2]! < before[2]!, `the image is darker (${before} to ${after})`)
    await editor.setContrast(25)
    assert.strictEqual(editor.contrast, 25)
    await editor.undo()
    assert.strictEqual(editor.contrast, 0, 'the slider undoes as one step')
    assert.strictEqual(editor.brightness, -50)
    await a11yAudit()
  })

  test('undo, redo and reset, with the buttons and the keys', async function (assert) {
    const photo = await picture()
    await render(<template><ImageEditor @src={{photo}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    await editor.rotateRight()
    await editor.addArrow()
    assert.true(editor.isEnabled('undo'))
    assert.false(editor.isEnabled('redo'))
    await editor.undo()
    assert.deepEqual(editor.markNames, [])
    assert.strictEqual(editor.announcement, 'Undone')
    assert.true(editor.isEnabled('redo'))
    await editor.redo()
    assert.deepEqual(editor.markNames, ['Arrow 1'])
    assert.strictEqual(editor.announcement, 'Redone')

    await editor.toolbar.focus()
    await pressKey('z', { ctrlKey: true })
    assert.deepEqual(editor.markNames, [], 'Ctrl+Z undoes')
    await pressKey('z', { ctrlKey: true, shiftKey: true })
    assert.deepEqual(editor.markNames, ['Arrow 1'], 'Ctrl+Shift+Z redoes')

    await editor.reset()
    assert.deepEqual(editor.markNames, [])
    assert.deepEqual(editor.imageSize, { width: 400, height: 300 })
    assert.strictEqual(editor.announcement, 'All edits removed')
    assert.false(editor.isEnabled('reset'))
    await editor.undo()
    assert.deepEqual(editor.markNames, ['Arrow 1'], 'a reset can be undone')
    assert.deepEqual(editor.imageSize, { width: 300, height: 400 })
    await a11yAudit()
  })

  test('save: @onSave gets the cropped, edited image as a PNG Blob', async function (assert) {
    const photo = await picture()
    const saved: Blob[] = []
    const onSave = (blob: Blob) => saved.push(blob)
    await render(<template><ImageEditor @src={{photo}} @onSave={{onSave}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    await editor.setCrop({ x: 20, y: 30, width: 120, height: 90 })
    await editor.rotateRight()
    await editor.save()
    assert.strictEqual(saved.length, 1)
    const [blob] = saved
    assert.strictEqual(blob!.type, 'image/png')
    assert.true(blob!.size > 0)
    const image = await inspect(blob!)
    assert.deepEqual([image.width, image.height], [90, 120], 'the crop, turned')
    assert.deepEqual(image.middle.slice(0, 3), [250, 204, 21], 'its middle is the sun')
    assert.strictEqual(editor.announcement, 'Saved')
    await a11yAudit()
  })

  test('save: @type picks the encoding', async function (assert) {
    const photo = await picture()
    const saved: Blob[] = []
    const onSave = (blob: Blob) => saved.push(blob)
    await render(
      <template>
        <ImageEditor @src={{photo}} @type="image/jpeg" @quality={{0.8}} @onSave={{onSave}} />
      </template>,
    )
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    await editor.save()
    assert.strictEqual(saved[0]!.type, 'image/jpeg')
    const image = await inspect(saved[0]!)
    assert.deepEqual([image.width, image.height], [400, 300])
    await a11yAudit()
  })

  test('a new @src loads a new image and starts a new history', async function (assert) {
    const photo = await picture()
    class Model {
      @tracked src: string | Blob = photo
    }
    const model = new Model()
    await render(<template><ImageEditor @src={{model.src}} /></template>)
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    await editor.rotateRight()
    const blob = await picture(200, 100)
    model.src = URL.createObjectURL(blob)
    await rerender()
    await editor.waitForImage()
    assert.deepEqual(editor.imageSize, { width: 200, height: 100 }, 'a URL loads too')
    assert.false(editor.isEnabled('undo'))
    URL.revokeObjectURL(model.src as string)
    await a11yAudit()
  })

  test('right to left: the toolbar starts on the right, and its arrow keys follow the text', async function (assert) {
    const photo = await picture()
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl"><ImageEditor @src={{photo}} /></div>
        </DirectionProvider>
      </template>,
    )
    const editor = new ImageEditorHarness()
    await editor.waitForImage()
    const crop = editor.toolButton('crop').getBoundingClientRect()
    const draw = editor.toolButton('draw').getBoundingClientRect()
    assert.true(crop.left > draw.left, 'the first tool is on the right')
    await editor.toolbar.focus()
    await editor.toolbar.press('ArrowLeft')
    assert.strictEqual(editor.toolbar.focusedLabel, 'Draw')
    await editor.pressOnHandle('se', 'ArrowLeft')
    assert.deepEqual(
      editor.crop,
      { x: 0, y: 0, width: 399, height: 300 },
      'a handle moves the way the key points',
    )
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function (assert) {
      const photo = await picture()
      await render(<template><ImageEditor @src={{photo}} /></template>)
      const editor = new ImageEditorHarness()
      await editor.waitForImage()
      await editor.addText()
      await settled()
      assert.deepEqual(unlocalized(undefined, [/^(1:1|4:3|16:9)$/]), [])
      await a11yAudit()
    })
  })
})

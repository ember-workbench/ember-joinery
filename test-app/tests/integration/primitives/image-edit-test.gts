import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  addMark,
  canRedo,
  canUndo,
  createImageEdit,
  filterOf,
  flipImage,
  isEdited,
  markAt,
  markBounds,
  moveMark,
  orientedSize,
  paintImageEdit,
  placeMark,
  placeRect,
  pushHistory,
  redoHistory,
  removeMark,
  renderImageEdit,
  resizeCrop,
  rotateImage,
  setCrop,
  setCropRatio,
  setImageFilter,
  startHistory,
  undoHistory,
  updateMark,
  type ImageEdit,
  type NewImageMark,
} from '@ember-joinery/primitives/image-edit'

const ARROW: NewImageMark = { kind: 'arrow', from: [10, 10], to: [50, 10], color: 'red', width: 2 }

module('Integration | primitives | image-edit', function (hooks) {
  setupRenderingTest(hooks)

  test('a new edit crops nothing and changes nothing', function (assert) {
    const edit = createImageEdit(400, 300)
    assert.deepEqual(edit.crop, { x: 0, y: 0, width: 400, height: 300 })
    assert.deepEqual(orientedSize(edit), { width: 400, height: 300 })
    assert.false(isEdited(edit))
    assert.strictEqual(filterOf(edit), 'none')
  })

  test('four quarter turns, or two flips, come back to the start', function (assert) {
    let edit: ImageEdit = addMark(
      setCrop(createImageEdit(400, 300), { width: 100, height: 50 }),
      ARROW,
    )
    edit = setCrop(edit, { x: 30, y: 40 })
    const start = edit
    edit = rotateImage(edit, 'right')
    assert.deepEqual(orientedSize(edit), { width: 300, height: 400 })
    assert.strictEqual(edit.rotation, 90)
    assert.deepEqual(edit.crop, { x: 210, y: 30, width: 50, height: 100 })
    for (let i = 0; i < 3; i++) edit = rotateImage(edit, 'right')
    assert.deepEqual(edit, start)
    assert.deepEqual(rotateImage(rotateImage(start, 'left'), 'right'), start)
    const flipped = flipImage(flipImage(start, 'horizontal'), 'horizontal')
    assert.deepEqual(flipped, start)
    assert.deepEqual(flipImage(flipImage(start, 'vertical'), 'vertical'), start)
    const mirrored = flipImage(start, 'vertical')
    assert.deepEqual(
      [mirrored.rotation, mirrored.flipped],
      [180, true],
      'a vertical flip is a mirror and a half turn',
    )
  })

  test('the crop: fields, ratios and handles stay inside the image', function (assert) {
    const edit = createImageEdit(400, 300)
    const square = setCropRatio(edit, '1:1')
    assert.deepEqual(square.crop, { x: 50, y: 0, width: 300, height: 300 })
    assert.deepEqual(setCrop(square, { width: 200 }).crop, { x: 50, y: 0, width: 200, height: 200 })
    assert.deepEqual(setCrop(edit, { x: -20, width: 5 }).crop, {
      x: 0,
      y: 0,
      width: 8,
      height: 300,
    })
    const se = resizeCrop(edit, 'se', -100, -100)
    assert.deepEqual(se.crop, { x: 0, y: 0, width: 300, height: 200 })
    assert.deepEqual(resizeCrop(se, 'move', 500, 500).crop, {
      x: 100,
      y: 100,
      width: 300,
      height: 200,
    })
    const corner = resizeCrop(square, 'nw', 100, 20)
    assert.strictEqual(corner.crop.width, corner.crop.height, 'a corner keeps the ratio')
    assert.strictEqual(corner.crop.x + corner.crop.width, 350, 'the opposite corner stays')
  })

  test('marks: add, move, place, find, change and remove', function (assert) {
    let edit = addMark(createImageEdit(400, 300), ARROW)
    assert.strictEqual(edit.marks[0]!.id, 1)
    assert.strictEqual(edit.nextId, 2)
    assert.deepEqual(markBounds(edit.marks[0]!), { x: 10, y: 10, width: 40, height: 0 })
    edit = moveMark(edit, 1, -50, 5)
    assert.deepEqual(
      markBounds(edit.marks[0]!),
      { x: 0, y: 15, width: 40, height: 0 },
      'it stops at the edge',
    )
    edit = placeMark(edit, 1, 100, 100)
    assert.deepEqual(markBounds(edit.marks[0]!), { x: 100, y: 100, width: 40, height: 0 })
    assert.strictEqual(markAt(edit, [120, 101], 2)?.id, 1)
    assert.strictEqual(markAt(edit, [10, 10]), undefined)
    edit = addMark(edit, { kind: 'text', at: [200, 200], text: 'Hi', color: 'red', size: 20 })
    edit = updateMark(edit, 2, { text: 'Hello' })
    assert.deepEqual(edit.marks[1], {
      id: 2,
      kind: 'text',
      at: [200, 200],
      text: 'Hello',
      color: 'red',
      size: 20,
    })
    assert.deepEqual(
      removeMark(edit, 1).marks.map(mark => mark.id),
      [2],
    )
  })

  test('filters and the history', function (assert) {
    const start = createImageEdit(10, 10)
    const bright = setImageFilter(start, 'brightness', 150)
    assert.strictEqual(bright.brightness, 100, 'kept within 100')
    assert.strictEqual(
      filterOf(setImageFilter(bright, 'contrast', -50)),
      'brightness(2) contrast(0.5)',
    )

    let history = startHistory(start)
    assert.false(canUndo(history))
    history = pushHistory(history, setImageFilter(start, 'brightness', 10), 'brightness')
    history = pushHistory(history, setImageFilter(start, 'brightness', 20), 'brightness')
    history = pushHistory(history, rotateImage(history.present, 'right'))
    assert.strictEqual(history.past.length, 2, 'steps with one tag merge')
    history = undoHistory(history)
    assert.strictEqual(history.present.brightness, 20)
    assert.true(canRedo(history))
    history = undoHistory(history)
    assert.strictEqual(history.present.brightness, 0)
    history = redoHistory(redoHistory(history))
    assert.strictEqual(history.present.rotation, 90)
    assert.false(canRedo(history))
  })

  test('renderImageEdit draws the crop, turned, as a Blob, and the modifiers place it', async function (assert) {
    const source = document.createElement('canvas')
    source.width = 40
    source.height = 20
    const context = source.getContext('2d')!
    context.fillStyle = '#ff0000'
    context.fillRect(0, 0, 20, 20)
    context.fillStyle = '#0000ff'
    context.fillRect(20, 0, 20, 20)
    const edit = setCrop(rotateImage(createImageEdit(40, 20), 'right'), { height: 20 })
    const blob = await renderImageEdit(source, edit)
    assert.strictEqual(blob.type, 'image/png')
    const bitmap = await createImageBitmap(blob)
    assert.deepEqual([bitmap.width, bitmap.height], [20, 20], 'the top half of the turned image')
    const out = document.createElement('canvas')
    out.width = 20
    out.height = 20
    out.getContext('2d')!.drawImage(bitmap, 0, 0)
    assert.deepEqual(
      [...out.getContext('2d')!.getImageData(10, 10, 1, 1).data],
      [255, 0, 0, 255],
      'the left half went to the top',
    )

    const box = edit.crop
    await render(
      <template>
        <div style="position: relative; width: 200px; height: 400px">
          <canvas id="painted" aria-hidden="true" {{paintImageEdit source edit}}></canvas>
          <div id="box" style="position: absolute" {{placeRect box 20 40}}></div>
        </div>
      </template>,
    )
    const painted = document.getElementById('painted') as HTMLCanvasElement
    assert.deepEqual([painted.width, painted.height], [20, 40], 'the canvas is the oriented image')
    assert.strictEqual(document.getElementById('box')!.style.height, '50%')
    await a11yAudit()
  })
})

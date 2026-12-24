# Image Edit

The edits of an image, as plain data: the crop, the rotation and flip, the marks, and the
brightness and contrast. Each function returns a new edit, so an undo history is a list of
them. It has no styles. The styled [Image Editor](/components/image-editor.md) uses it.

<Example @name="image-edit-headless" @title="Edits as plain data" />

## Usage

```ts
import {
  createImageEdit,
  pushHistory,
  renderImageEdit,
  rotateImage,
  setCrop,
  setCropRatio,
  startHistory,
  undoHistory,
} from '@ember-joinery/primitives/image-edit'

let history = startHistory(createImageEdit(image.naturalWidth, image.naturalHeight))
history = pushHistory(history, setCropRatio(history.present, '1:1'))
history = pushHistory(history, setCrop(history.present, { width: 200 }))
history = pushHistory(history, rotateImage(history.present, 'right'))
history = undoHistory(history)

const blob = await renderImageEdit(image, history.present, { type: 'image/png' })
```

- Every position is in pixels of the oriented image: the source after its rotation and flip,
  before the crop.
- A rotation or a flip moves the crop and the marks with the image.
- `renderImageEdit()` draws the crop with its filters and marks on a canvas, and encodes it.
  `settled()` waits for it.
- A push with the same tag as the last push replaces that step. Use it for the steps of one
  slide or one run of keys, so that they undo together.

## API

### The edit

| Export                                                  | What it does                                                                             |
| ------------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| `ImageEdit`                                             | `{ width, height, rotation, flipped, crop, ratio, marks, brightness, contrast, nextId }` |
| `createImageEdit(width, height)`                        | No edits: the crop is the whole image                                                    |
| `orientedSize(edit)`                                    | The image's size after its rotation                                                      |
| `isEdited(edit)`                                        | Whether the edit changes anything                                                        |
| `rotateImage(edit, 'left' \| 'right')`                  | A quarter turn                                                                           |
| `flipImage(edit, 'horizontal' \| 'vertical')`           | A mirror                                                                                 |
| `CropRatio`, `CROP_RATIOS`                              | `free`, `1:1`, `4:3` and `16:9`                                                          |
| `setCropRatio(edit, ratio)`                             | The largest crop of the ratio, centred on the old crop                                   |
| `setCrop(edit, changes)`                                | Some of the crop's `x`, `y`, `width` and `height`, kept in the image                     |
| `resizeCrop(edit, handle, dx, dy)`                      | Moves a handle (`n`, `ne`… `nw`) or the box (`move`)                                     |
| `fitCrop(edit, rect)`, `ratioValue(ratio)`              | A rectangle kept in the image and to the ratio, and a ratio's number                     |
| `setImageFilter(edit, filter, value)`, `filterOf(edit)` | Brightness or contrast from -100 to 100, and the CSS `filter` for them                   |

### Marks

| Export                                                    | What it does                                                                          |
| --------------------------------------------------------- | ------------------------------------------------------------------------------------- |
| `ImageMark`                                               | A `DrawMark` (`points`), an `ArrowMark` (`from`, `to`) or a `TextMark` (`at`, `text`) |
| `addMark(edit, mark)`                                     | Adds a mark on top. Its id is `edit.nextId`.                                          |
| `updateMark`, `removeMark`, `markOf`                      | Change, remove or find a mark by its id                                               |
| `moveMark(edit, id, dx, dy)`, `placeMark(edit, id, x, y)` | Move a mark, kept in the image                                                        |
| `markBounds(mark)`, `markAt(edit, point, slop?)`          | The box around a mark, and the top mark under a point                                 |
| `markSizes(edit)`                                         | A line's width, an arrow's length and a text's size for the image                     |

### History and drawing

| Export                                                     | What it does                                                                   |
| ---------------------------------------------------------- | ------------------------------------------------------------------------------ |
| `startHistory(value)`, `pushHistory(history, value, tag?)` | An undo history of plain values                                                |
| `undoHistory`, `redoHistory`, `canUndo`, `canRedo`         | Move through it                                                                |
| `drawImageEdit(canvas, image, edit, options?)`             | Draws the edit. `{ crop: true }` draws the crop only.                          |
| `renderImageEdit(image, edit, { type, quality })`          | The crop as a `Blob`                                                           |
| `loadEditImage(src)`                                       | Loads and decodes a URL or a `Blob`                                            |
| `{{paintImageEdit image edit}}`                            | Draws the edit on a `<canvas>` whenever it changes                             |
| `{{placeRect rect width height}}`                          | Places an element on a rectangle of the image, in percentages                  |
| `{{sizeImageStage width height zoom}}`                     | Sizes the image's element, and sets `--jn-image-editor-zoom`                   |
| `{{afterRenderOf callback ...keys}}`                       | Calls `callback` after the first render, and after each one that changes a key |
| `afterImageEditRender(callback)`                           | Calls `callback` once the current render is over. `settled()` waits for it.    |

The modifiers set styles through the CSSOM, so a strict Content Security Policy allows them.

## Accessibility

The edits are data. The component that shows them gives each drag a way with single clicks too
([WCAG 2.2 SC 2.5.7](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements.html)).
The Image Editor does that.

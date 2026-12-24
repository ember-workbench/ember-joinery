# Image Editor

Crops, rotates, flips and marks an image, and changes its brightness and contrast. Undo and redo
go back and forward through the edits. Save gives the edited image as a `Blob`.

shadcn/ui has no image editor. This is Joinery's own. It keeps its edits in the primitives'
[Image Edit](/primitives/image-edit.md), and shows the image in a [Pan Zoom](/components/pan-zoom.md).

<Example @name="image-editor-demo" @title="Image Editor" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add image-editor
```

It also copies the components that it uses: Alert, Button, Icon, Input, Label, Native Select,
Pan Zoom, Slider, Spinner, Toggle and Toolbar.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { ImageEditor } from '@ember-joinery/ember'
```

## Usage

```gts
import { ImageEditor } from '@ember-joinery/ember'

<template>
  <ImageEditor @src={{this.photo}} @alt="Our team at the lake" @onSave={{this.upload}} />
</template>
```

- `@src` is a URL or a `Blob`, such as a `File` from a file input.
- A URL must be on the page's origin, or its server must send CORS headers. Otherwise the
  browser does not let the editor read the pixels, and the image does not load.
- Save draws the edits on a canvas and calls `@onSave` with a PNG `Blob`. Give `@type` for
  another format, such as `image/jpeg`.
- The editor sends nothing over the network. Your app stores the `Blob`.

## The edits

| Edit                   | With a pointer                                        | Without a drag                                                        |
| ---------------------- | ----------------------------------------------------- | --------------------------------------------------------------------- |
| Crop                   | Drag a handle, or drag inside the crop box to move it | Type X, Y, Width and Height, or press the arrow keys on a handle      |
| Aspect ratio           | Choose Free, 1:1, 4:3 or 16:9                         | The same select                                                       |
| Rotate and flip        | The toolbar's buttons                                 | The same buttons                                                      |
| Draw                   | Drag on the image with the Draw tool                  | Click points with the Draw tool: each click adds a point              |
| Arrow                  | Drag on the image with the Arrow tool                 | Click the image, or press "Add arrow"                                 |
| Text                   | Click the image with the Text tool                    | Press "Add text", then type the words                                 |
| Move a mark            | Drag the selected mark                                | Type X and Y, or press the arrow keys on the mark                     |
| Delete a mark          | The delete button in the marks list                   | The same button, or `Delete` on the selected mark                     |
| Brightness, contrast   | Slide the slider                                      | The slider's keys                                                     |
| Undo, redo, reset      | The toolbar's buttons                                 | `Ctrl+Z`, `Ctrl+Shift+Z` or `Ctrl+Y`                                  |
| Zoom and pan the image | The wheel, a pinch, or a drag outside the crop box    | The view's buttons and keys (see [Pan Zoom](/components/pan-zoom.md)) |

Each drag has a way to do the same with single clicks. This satisfies
[WCAG 2.2 SC 2.5.7 Dragging Movements](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements.html).

The crop and the marks are in pixels of the image, after its rotation. A rotation or a flip
moves the crop and the marks with the image. A fixed ratio keeps the crop's shape: a new width
sets the height, and a new height sets the width.

## Edit a file

Give a `File` from a file input to `@src`. Give `@type` and `@quality` to save a JPEG.

<Example @name="image-editor-file" @title="Edit a file" />

## RTL

The toolbar starts on the right, and its arrow keys follow the reading direction. The crop
handles and the marks move in the direction that the arrow key points.

<Example @name="image-editor-rtl" @title="RTL" @dir="rtl" />

## API Reference

### ImageEditor

| Argument   | Type                    | Default              | What it does                                                 |
| ---------- | ----------------------- | -------------------- | ------------------------------------------------------------ |
| `@src`     | `string \| Blob`        |                      | The image: a URL or a `Blob`. A new value loads a new image. |
| `@onSave`  | `(image: Blob) => void` |                      | Called with the edited image when the user presses Save      |
| `@type`    | `string`                | `image/png`          | The format that Save writes, such as `image/jpeg`            |
| `@quality` | `number`                |                      | The quality of a JPEG or a WebP, from 0 to 1                 |
| `@color`   | `string`                | `#e11d48`            | The colour of new marks: a CSS colour                        |
| `@alt`     | `string`                | "The image you edit" | The image's text alternative                                 |
| `@label`   | `string`                | "Image editor"       | The region's accessible name                                 |
| `@name`    | `string`                |                      | Its name, for `ImageEditorHarness` (`data-test-jn-name`)     |

It yields nothing. Attributes go on the root `<div>`, which is a `region`.

A new `@src` starts a new history. The browser writes PNG for a type that it cannot encode.

### Data attributes

| Attribute           | Value                             |
| ------------------- | --------------------------------- |
| `class`             | `jn-image-editor`                 |
| `data-slot`         | `image-editor`                    |
| `data-state`        | `loading`, `ready` or `error`     |
| `data-tool`         | `crop`, `draw`, `arrow` or `text` |
| `data-test-jn`      | `image-editor`                    |
| `data-test-jn-name` | its `@name`                       |

### Built-in strings

Each string is a message in `messages.ts`, with an id that starts with
`joinery.image-editor.`. Translate them as [Translation](/primitives/i18n.md) tells.

## Keyboard interactions

The tools and actions are a WAI-ARIA [toolbar](https://www.w3.org/WAI/ARIA/apg/patterns/toolbar/).

| Key                       | Where                | What it does                                   |
| ------------------------- | -------------------- | ---------------------------------------------- |
| `Tab`                     | Anywhere             | Moves to the toolbar, the view, then the panel |
| `ArrowRight`, `ArrowLeft` | The toolbar          | Moves to the next or the previous control      |
| `Home`, `End`             | The toolbar          | Moves to the first or the last control         |
| `Enter`, `Space`          | A control            | Presses it                                     |
| Arrow keys                | A crop handle or box | Moves it 1 pixel. With `Shift`, 10 pixels.     |
| Arrow keys                | The selected mark    | Moves it 1 pixel. With `Shift`, 10 pixels.     |
| `Delete`, `Backspace`     | The selected mark    | Deletes it                                     |
| `Ctrl+Z`                  | Outside a text field | Undoes the last edit                           |
| `Ctrl+Shift+Z`, `Ctrl+Y`  | Outside a text field | Redoes it                                      |

A run of arrow keys on one handle or one mark undoes as one step. So does one slide of a slider.
The view itself has the keys of a [Pan Zoom](/components/pan-zoom.md).

## Accessibility

- The root is a `region` named "Image editor". The toolbar is a `toolbar` named "Edit tools".
- The tools are toggle buttons with `aria-pressed`. A button that cannot act now has
  `aria-disabled`, so it keeps its place in the toolbar.
- The image is a `canvas` with `role="img"` and the text of `@alt`.
- Each crop handle and the selected mark is a button with a name, such as "Top left corner of
  the crop". Its description tells the keys.
- The marks list names each mark, such as "Arrow 1". Its buttons select and delete them.
- A `status` region announces each change: "Rotated right", "Crop 200 by 200 at 0, 0", "Undone".
- Text marks become pixels when you save. Put the words in your own alt text too.

## Testing

`ImageEditorHarness` drives the component. Positions are in pixels of the image, after its
rotation, as the fields show them.

```ts
import { ImageEditorHarness } from '@ember-joinery/test-support'

const editor = new ImageEditorHarness('photo')
await editor.waitForImage()
await editor.setRatio('1:1')
await editor.setCrop({ width: 200 })
assert.deepEqual(editor.crop, { x: 0, y: 0, width: 200, height: 200 })
await editor.save()
```

| Member                                                            | What it is                                                         |
| ----------------------------------------------------------------- | ------------------------------------------------------------------ |
| `state`, `isReady`, `waitForImage()`                              | Its `data-state`, and a wait until the image loads or fails        |
| `label`, `announcement`                                           | Its accessible name, and the text the status region announced last |
| `toolbar`, `view`                                                 | The `ToolbarHarness` of the tools, and the `PanZoomHarness`        |
| `stage`, `canvas`, `imageSize`                                    | The image's element, its canvas, and its size after the rotation   |
| `tool`, `toolButton(tool)`, `chooseTool(tool)`                    | The tool that is on, a tool's toggle, and a press on it            |
| `button(name)`, `isEnabled(name)`, `clickButton(name)`            | A toolbar button, such as `undo`, and whether it can act now       |
| `rotateLeft()`, `rotateRight()`                                   | Turn the image a quarter turn                                      |
| `flipHorizontal()`, `flipVertical()`                              | Flip the image                                                     |
| `undo()`, `redo()`, `reset()`                                     | Press the button                                                   |
| `save()`                                                          | Press Save, then wait for `@onSave`                                |
| `crop`, `ratio`, `setRatio(ratio)`, `setCrop(values)`             | The crop and its ratio, read from and typed into the fields        |
| `handle(name)`, `handleLabels`                                    | A crop handle, such as `se` or `move`, and each handle's name      |
| `pressOnHandle(name, key)`, `dragHandle(name, dx, dy)`            | Press a key on a handle, or drag it                                |
| `brightness`, `contrast`, `setBrightness(n)`, `setContrast(n)`    | The filters, read and set with the sliders' keys                   |
| `brightnessSlider`, `contrastSlider`                              | The `SliderHarness` of each filter                                 |
| `marks`, `markNames`, `selectedMark`                              | The marks list, each mark's name, and the selected one             |
| `addArrow()`, `addText(text?)`                                    | Press "Add arrow" or "Add text"                                    |
| `selectMark(name)`, `deleteMark(name)`                            | Select or delete a mark by its name in the list                    |
| `markBox`, `markPosition`, `markText`                             | The selected mark's box, its position and its words                |
| `moveMarkTo(x, y)`, `setMarkText(text)`, `pressOnMark(key)`       | Move or change the selected mark                                   |
| `clickAt([x, y])`, `dragOnImage(from, ...to)`, `dragMark(dx, dy)` | Use the pointer on the image                                       |

## Upstream

shadcn/ui has no image editor, so there is no upstream source and no parity map. The Camera
Controls PRD (`docs/prd/2026-12-08-camera-controls`) records this as decision DEC-1. This is
its work item WI-6.

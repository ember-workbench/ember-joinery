# File Upload

A drop zone to choose files, the list of chosen files, and an upload queue. Each upload in the queue
has a progress bar. File Upload takes one file or many.

<div class="callout">

**An opt-in add-on.** File Upload is its own package, `@ember-joinery/file-upload`, built on
[ember-file-upload](https://ember-file-upload.pages.dev). Nothing in Joinery's core packages
imports it, so an app that does not install it does not load ember-file-upload.

</div>

shadcn/ui has no file upload, so Joinery builds this one from the nearest shadcn parts. The zone is
a dashed box that holds Empty's icon, title and description. Each file is an outlined Item with a
preview, its name and size, and a remove Button. An upload adds a Progress bar to the row of its
file. File Upload follows the style, base colour and radius that you pick, as those parts do.

<Example @name="file-upload-demo" @title="File Upload" />

## Installation

File Upload is an add-on, so it comes in its own package. That package depends on ember-file-upload.
Install `tracked-built-ins`, the peer of that library, with it:

```bash
pnpm add @ember-joinery/file-upload @ember-joinery/ember tracked-built-ins
```

`npx ember-joinery add` cannot copy the source of an add-on package yet
([Copy components](/getting-started/copy.md)). Install the package.

It ships no CSS of its own. Joinery's `joinery.css` (or any of its styles) styles its parts, as it
styles every component. Import the CSS once (see [Installation](/getting-started/installation.md)).
Then import the component where you use it:

```gts
import { FileUpload } from '@ember-joinery/file-upload'
```

## Usage

```gts
<FileUpload @accept=".pdf" @value={{this.files}} @onValueChange={{this.setFiles}} />
```

The value is always a list (`@value`, `@defaultValue` and `@onValueChange`, controlled or not). It
is a list of `File`s or, with `@upload`, of what each upload resolved to. Without `@multiple`, the
value holds one file at most, and a new choice replaces that file. With that argument, the files add
up. Choose files with the file picker (a press on the zone, or Enter or Space on its input). You can
also drop files on the zone.

File Upload passes `@accept` to the input as `accept`, for example `.pdf`, `image/*` or `text/csv`.
The same filter applies to files that you drop on the zone and to files from the picker. The "All
files" choice of the picker lets any file through. The zone names each file that the filter turns
away, under its prompt. Without `@multiple`, a drop of several files takes the first file and names
the others as left out.

The list shows each file of the value: a preview, the name, kind and size, and a remove button. An
image file shows the image as its preview; any other file shows an icon for its kind.

## Composition

Without a block, `FileUpload` renders its zone, its list and its queue, in that order. With
one, it yields them as parts, to lay out as you like, with its files and uploads:

```text
FileUpload
├── u.Dropzone
├── u.List
└── u.Queue
```

```gts
<FileUpload @multiple={{true}} @upload={{this.upload}} as |u|>
  <u.Dropzone />
  <p>{{u.files.length}} attached</p>
  <u.List />
  <u.Queue />
</FileUpload>
```

## Uploading as files are chosen

Give the component `@upload`, a function that receives each file as ember-file-upload's
`UploadFile`. It returns a promise of what the value keeps: a record, an id or a URL, for example.
Until the promise settles, the file waits in the queue with a Progress bar, which follows
`file.progress`. The library's `file.upload(url)` keeps that progress up to date. If the promise
rejects, the row turns destructive, shows the message of the error and keeps nothing. You can retry
or remove that row.

The second argument of the function, `{ signal }`, is an `AbortSignal`. It aborts when the file
leaves the queue before its upload settles. That occurs when a new choice replaces the file, or when
the component leaves the page. Pass the signal to `fetch` to cancel the request. In all cases, the
component drops a result that the upload settles with after that.

```ts
import type { UploadFn } from '@ember-joinery/file-upload'

const upload: UploadFn<Attachment> = async file => {
  const response = await file.upload('/api/attachments')
  return response.json() // e.g. { id: 7, name: 'notes.pdf', size: 1200, url: '…' }
}

// With fetch, which takes the signal:
const send: UploadFn<Attachment> = async (file, options) => {
  const response = await fetch('/api/attachments', {
    method: 'POST',
    body: file.file,
    signal: options?.signal,
  })
  return response.json()
}
```

The list names a value with `@nameOf` (by default a file's name, or a record's `name` or `label`).
It gets the size with `@sizeOf` (its `size`). It gets the preview with `@previewOf` (the contents of
an image file).

<Example @name="file-upload-upload" @title="Upload on choose" />

<div class="callout">

**Submitting while files upload.** The value holds a file only after its upload resolves. While any
upload runs, the component has `data-uploading`, its queue is `aria-busy`, and its block gets
`u.isUploading`. Disable your submit button while that value is true. Without `@multiple`, a new
choice replaces a file that is still uploading. That file leaves ember-file-upload's queue, and the
component drops the result of its upload.

</div>

## A zone of your own

`u.Dropzone` takes a block, in place of its icon, prompt and hint. The block gets `zone.isDragging`,
which is true while the user drags files over the zone. The block names the zone's file input, so
say what a press on it does. Anything in the block is inside the zone's `<label>`, so a press
anywhere in it opens the file picker. Draw a "browse" button with `asButton` on a `<span>`. Do not
add a separate `<button>`.

<Example @name="file-upload-dropzone" @title="A zone of your own" />

## Disabled

`@disabled` disables the input, ignores drops, hides the remove and Retry buttons and dims the
zone.

<Example @name="file-upload-disabled" @title="Disabled" />

## RTL

Joinery's styles use logical properties. Inside an element with `dir="rtl"`, File Upload lays out
from right to left (see [Direction](/primitives/direction.md)). The media of each file moves to the
right, and its buttons move to the left. A progress bar fills from the right. Every string is an
argument. `@locale` writes the sizes in the language of the page.

<Example @name="file-upload-rtl" @title="RTL" @dir="rtl" />

## API Reference

### FileUpload

| Argument             | Type                                | Default                     | What it does                                                                  |
| -------------------- | ----------------------------------- | --------------------------- | ----------------------------------------------------------------------------- |
| `@multiple`          | `boolean`                           | `false`                     | Whether it takes more than one file; if not, a new choice replaces the file   |
| `@accept`            | `string`                            | any                         | Which files to take, as `<input accept>` reads it, for the picker and drops   |
| `@disabled`          | `boolean`                           | `false`                     | Whether it takes no files and removes none                                    |
| `@value`             | `T[]`                               |                             | The files (or upload results), controlled                                     |
| `@defaultValue`      | `T[]`                               | `[]`                        | The files it starts with, uncontrolled                                        |
| `@onValueChange`     | `(value: T[]) => void`              |                             | Called with the new list whenever a file is added or removed                  |
| `@upload`            | `(file: UploadFile) => Promise<T>`  |                             | Uploads each file as it is chosen; the value keeps what it resolves to        |
| `@queue`             | `Queue` (ember-file-upload's)       | its own                     | The queue to put the files in, such as one of the `file-queue` service's      |
| `@nameOf`            | `(value: T) => string`              | a file's or record's `name` | A value's name in the list                                                    |
| `@sizeOf`            | `(value: T) => number \| undefined` | its `size`                  | A value's size in bytes                                                       |
| `@previewOf`         | `(value: T) => string \| undefined` | an image file's contents    | A URL of an image of a value                                                  |
| `@locale`            | `string`                            | the translator's            | The locale sizes are written in                                               |
| `@id`                | `string`                            |                             | The file input's `id`, so a `<FieldLabel for>` names it                       |
| `@label`             | `string`                            |                             | The file input's `aria-label`, in place of the zone's text                    |
| `@required`          | `boolean`                           | `false`                     | Whether a file is required                                                    |
| `@invalid`           | `boolean`                           | `false`                     | `aria-invalid` on the input, and a destructive border on the zone             |
| `@describedBy`       | `string`                            |                             | The input's `aria-describedby`, such as a FieldDescription's id               |
| `@prompt`            | `string`                            | `Choose a file`             | The zone's call to action (`Choose files` with `@multiple`)                   |
| `@hint`              | `string`                            | `or drag and drop here`     | What follows it, while it takes files                                         |
| `@dropLabel`         | `string`                            | `Drop to add`               | What the zone says while files are dragged over it                            |
| `@description`       | `string`                            | `@accept`                   | A line under the hint                                                         |
| `@rejectedLabel`     | `(names: string[]) => string`       | `Not an accepted type: …`   | Names the files a choice or drop turned away, as `@accept` does not take them |
| `@leftOutLabel`      | `(names: string[]) => string`       | `One file at a time; …`     | Names the files a drop of several left out, without `@multiple`               |
| `@removeLabel`       | `(name: string) => string`          | `Remove cv.pdf`             | Names a file's remove button                                                  |
| `@retryLabel`        | `(name: string) => string`          | `Retry cv.pdf`              | Names a failed upload's retry button                                          |
| `@progressLabel`     | `(name: string) => string`          | `Uploading cv.pdf`          | Names a file's progress bar                                                   |
| `@uploadFailedLabel` | `string`                            | `Upload failed`             | The error a failed upload shows when it rejects without a message             |
| `@unknownKindLabel`  | `string`                            | `FILE`                      | The kind shown for a file whose name has no extension (`README`)              |
| `@name`              | `string`                            |                             | Its name, for `FileUploadHarness` (`data-test-jn-name`)                       |

`T` is `File` unless `@upload` gives another type. It takes attributes on its element, `class`
included. `UploadFn<T>` is the type of `@upload`. The package also exports
`acceptsFile(file, accept)`, `fileKind(name, unknown)` and `formatFileSize(bytes, locale)`, which
the component uses to filter and label files.

### The parts

| Part         | What it is                                                                                   |
| ------------ | -------------------------------------------------------------------------------------------- |
| `u.Dropzone` | ember-file-upload's `FileDropzone`: the dashed zone, its hidden input, and its status region |
| `u.List`     | An `ItemGroup` of the value's files, rendered while it holds one                             |
| `u.Queue`    | An `ItemGroup` of the uploads running or failed, rendered while there is one                 |

Each part takes attributes, `class` included. The attributes of `u.Dropzone` go on the zone. Its
block gets `{ isDragging, isSupported }`.

| Yield             | What it is                                                                           |
| ----------------- | ------------------------------------------------------------------------------------ |
| `u.files`         | The value's files as the list shows them: `value`, `name`, `kind`, `size`, `preview` |
| `u.uploads`       | The uploads in the queue: `name`, `progress`, `state`, `error`, `file`               |
| `u.isUploading`   | Whether an upload is running                                                         |
| `u.remove(value)` | Takes a value out of the list                                                        |
| `u.clear()`       | Empties the list                                                                     |
| `u.retry(upload)` | Uploads a failed file again (not a running one, and none while disabled)             |
| `u.queue`         | ember-file-upload's queue the files go into                                          |

### Data attributes

| Part   | Attribute           | Value                                                     |
| ------ | ------------------- | --------------------------------------------------------- |
| root   | `class`             | `jn-file-upload`                                          |
| root   | `data-slot`         | `file-upload`                                             |
| root   | `data-multiple`     | present with `@multiple`                                  |
| root   | `data-disabled`     | present while `@disabled`                                 |
| root   | `data-uploading`    | present while files upload                                |
| root   | `data-test-jn`      | `file-upload`                                             |
| zone   | `data-slot`         | `file-upload-dropzone`                                    |
| zone   | `data-dragging`     | present while files are dragged over it                   |
| zone   | `data-invalid`      | present with `@invalid`                                   |
| zone   | `data-test-jn-part` | `dropzone`                                                |
| input  | `data-test-jn-part` | `input`                                                   |
| status | `role`              | `status`, always there; empty until files are turned away |
| status | `data-test-jn-part` | `status` (its messages: `rejected`, `left-out`)           |
| list   | `data-test-jn-part` | `list` (the queue's: `queue`)                             |
| queue  | `aria-busy`         | `true` while files upload                                 |
| a file | `data-slot`         | `item` (an outlined, small Item)                          |
| a file | `data-state`        | `done` in the list; `uploading` or `error` in the queue   |
| a file | `data-test-jn-name` | the file's name                                           |

## Keyboard interactions

| Key              | What it does                                                   |
| ---------------- | -------------------------------------------------------------- |
| `Tab`            | Moves focus to the zone's file input, then each file's buttons |
| `Enter`, `Space` | On the input, opens the file picker; on a button, presses it   |

Drag and drop has no keyboard equivalent, so the file picker is always available to choose files.

After a removal, focus goes to the remove button of the next row (or the row before it). When the
list is empty, focus goes to the file input. Retry removes the buttons of a failed row while it
uploads again. So focus moves to the Retry button of the next failed row (or the one before it).
When no failed row is left, focus goes to the file input. Rows stay in place while other rows appear
and disappear, so focus is never lost.

## Accessibility

- The accessible name of the file input is the text of a `<FieldLabel for>`, else the text of the
  zone. `@label` names the input instead. The input stays in the tab order, and the zone shows the
  focus ring while the input has focus.
- The list and the queue are lists (`role="list"`), and each file is a list item. A preview is
  decorative (`alt=""`): the name beside it says what it is.
- The accessible name of each remove button, retry button and progress bar includes its file name. A
  progress bar has the percentage as its value.
- A status region (`role="status"`) names the files that a choice or a drop turned away. It is
  always in the page, empty until then, so screen readers announce its new text.
- While files upload, the queue is `aria-busy`. The zone, the list and the status region are not, so
  screen readers announce their changes immediately.

## Testing

`FileUploadHarness`, from `@ember-joinery/file-upload/test-support`, chooses and drops files,
and reads and removes what the list and the queue show. `select` and `drop` do not wait for
`@upload`; `waitForUploads()` does.

```ts
import { FileUploadHarness } from '@ember-joinery/file-upload/test-support'

const attachments = new FileUploadHarness('attachments')
await attachments.select(new File(['%PDF'], 'cv.pdf', { type: 'application/pdf' }))
await attachments.drop(photo)
await attachments.read('uploading').should.eql(['cv.pdf', 'photo.png'])
await attachments.waitForUploads()
await attachments.read('files').should.eql(['cv.pdf', 'photo.png'])
await attachments.file('cv.pdf').read('details').should.equal('PDF · 184.3 kB')
await attachments.remove('cv.pdf')
```

| Member             | What it is                                                          |
| ------------------ | ------------------------------------------------------------------- |
| `dropzone`         | The zone                                                            |
| `input`            | Its hidden file input                                               |
| `text`             | What the zone says                                                  |
| `label`            | The input's `aria-label`, else the zone's text                      |
| `accept`           | Which files it takes, or `''`                                       |
| `isMultiple`       | Whether it takes more than one                                      |
| `isDisabled`       | Whether it takes none                                               |
| `isDragging`       | Whether files are dragged over it                                   |
| `isFocused`        | Whether its input has focus                                         |
| `isUploading`      | Whether an upload is running (the queue's `aria-busy`)              |
| `status`           | The zone's status region                                            |
| `rejected`         | What it says about the files `@accept` turned away                  |
| `leftOut`          | What it says about the files a drop left out, without `@multiple`   |
| `list`, `queue`    | The list and the queue, or `null` while they hold nothing           |
| `items`            | A `FileUploadItemHarness` for every row, the list's and the queue's |
| `files`            | The names in the list                                               |
| `uploading`        | The names uploading                                                 |
| `failed`           | The names whose upload failed                                       |
| `file(name)`       | The row of the file with this name                                  |
| `select(...files)` | Chooses files, as the file picker does                              |
| `drag(...files)`   | Drags files over the zone                                           |
| `leave()`          | Drags them away again                                               |
| `drop(...files)`   | Drops files on the zone                                             |
| `remove(name)`     | Presses the remove button of that file                              |
| `retry(name)`      | Presses Retry on that failed upload                                 |
| `waitForUploads()` | Waits until nothing is uploading                                    |

`FileUploadItemHarness` extends [`ItemHarness`](/components/item.md). It adds `fileName`, `state`
(`done`, `uploading` or `error`), `details` (the kind and size, or the error), `preview` and
`hasPreview`. It also adds `progress` and `progressBar` (a `ProgressHarness`), `canRemove`,
`removeButton` and `retryButton`, and `remove()` and `retry()`.

## Built on

[ember-file-upload](https://github.com/adopted-ember-addons/ember-file-upload) 10: its
`FileDropzone` and `Queue`. The `selectFile` modifier of the queue takes the files from the file
picker, and `@upload` receives its `UploadFile`. Each `FileUpload` makes its own queue, so it needs
no service. Also, the files of one test never mix with the files of another. Or give it a queue of
the library's `file-queue` service with `@queue`. Then an app can see every upload in one place.

As ember-file-upload does, a drop takes only files dragged from the desktop, not images dragged
from another page. Its modifier empties the input after each choice. The user can then choose the
same file again. The input does not send the files with a native `<form>`, so keep the value and
send it yourself.

Formwright's `@ember-formwright/file-upload` offers the same as the `file` and `files` controls.
This component is the standalone version, for use without a form library. The examples on this page
port Formwright's guide examples for it.

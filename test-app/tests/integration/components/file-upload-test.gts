import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { clearRender, getRootElement, render, rerender, settled } from '@ember/test-helpers'
import { fn, get } from '@ember/helper'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Queue, type UploadFile } from 'ember-file-upload'
import {
  File as FileIcon,
  FileArchive,
  FileAudio,
  FileImage,
  FileSpreadsheet,
  FileText,
  FileVideo,
} from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { FieldDescription, FieldLabel, Field } from '@ember-joinery/ember'
import Icon, { type IconNode } from '@ember-joinery/ember/components/icon'
import { IconHarness, tab, tabOrder, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { FileUpload, acceptsFile, fileKind, formatFileSize } from '@ember-joinery/file-upload'
import { UploadParts } from 'test-app/tests/helpers/harnesses/components/file-upload'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** A colour as the browser resolves it, for comparing with a token. */
function resolved(color: string): string {
  const probe = document.createElement('span')
  probe.style.color = color
  getRootElement().append(probe)
  const value = getComputedStyle(probe).color
  probe.remove()
  return value
}

/** Whether a URL still loads: a revoked object URL doesn't. */
async function loads(url: string): Promise<boolean> {
  try {
    await (await fetch(url)).blob()
    return true
  } catch {
    return false
  }
}

/** Waits for the zone's colour transitions (`transition-colors`) to end. */
async function transitioned(element: Element): Promise<void> {
  await Promise.all(element.getAnimations().map(animation => animation.finished))
}

const noPreview = () => undefined

const file = (name: string, bytes: number, type: string) =>
  new File([new Uint8Array(bytes)], name, { type })

// A 1×1 PNG, so a preview has a real image to show.
const PNG = Uint8Array.from(
  atob(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  ),
  c => c.charCodeAt(0),
)
const photo = () => new File([PNG], 'photo.png', { type: 'image/png' })

/** An upload the test settles by hand, moving its progress as it likes. */
class Uploads {
  pending = new Map<
    string,
    { file: UploadFile; resolve: (v: unknown) => void; reject: (e: unknown) => void }
  >()
  /** The signal each file's latest upload was given. */
  signals = new Map<string, AbortSignal | undefined>()

  upload = (upload: UploadFile, options?: { signal: AbortSignal }): Promise<unknown> =>
    new Promise((resolve, reject) => {
      this.pending.set(upload.name, { file: upload, resolve, reject })
      this.signals.set(upload.name, options?.signal)
    })

  async progress(name: string, progress: number): Promise<void> {
    this.pending.get(name)!.file.progress = progress
    await settled()
  }

  async resolve(name: string, value: unknown): Promise<void> {
    this.pending.get(name)!.resolve(value)
    this.pending.delete(name)
    await settled()
  }

  async reject(name: string, error: unknown): Promise<void> {
    this.pending.get(name)!.reject(error)
    this.pending.delete(name)
    await settled()
  }
}

module('Integration | components | file-upload', function (hooks) {
  setupRenderingTest(hooks)

  test('a dashed drop zone in Empty’s look, around a visually hidden file input', async function () {
    await render(<template><FileUpload @name="resume" @accept=".pdf" /></template>)
    const upload = new UploadParts('resume')

    await upload.classesOf('element').should.include('jn-file-upload')
    await upload.attributeOf('element', 'data-slot').should.equal('file-upload')
    await upload.attributeOf('element', 'data-multiple').should.be.null()
    await upload.attributeOf('element', 'aria-busy').should.be.null()
    await upload.classesOf('dropzone').should.include('jn-file-upload-dropzone')
    await upload.attributeOf('dropzone', 'data-slot').should.equal('file-upload-dropzone')
    await upload.styleOf('dropzone', 'border-top-style').should.equal('dashed')
    await upload.styleOf('dropzone', 'border-top-width').should.equal('1px')
    await upload.styleOf('dropzone', 'border-top-color').should.equal(resolved('var(--input)'))
    // rounded-lg
    await upload.styleOf('dropzone', 'border-top-left-radius').should.equal('10px')
    // p-6
    await upload.styleOf('dropzoneLabel', 'padding-top').should.equal('24px')
    await upload.styleOf('dropzoneLabel', 'cursor').should.equal('pointer')

    // Empty's icon media: Nova's size-8
    await upload.styleOf('dropzoneMedia', 'width').should.equal('32px')
    await upload.styleOf('dropzoneMedia', 'background-color').should.equal(resolved('var(--muted)'))
    await upload.find(IconHarness).read('isDecorative').should.be.true()
    // Empty's title
    await upload.styleOf('dropzoneTitle', 'font-weight').should.equal('500')
    // the title in the text colour, the hint muted
    await upload
      .styleOf('dropzoneTitle', 'color')
      .should.not.equal(resolved('var(--muted-foreground)'))
    await upload.styleOf('dropzoneHint', 'color').should.equal(resolved('var(--muted-foreground)'))

    await upload.read('text').should.equal('Choose a file or drag and drop here .pdf')
    await the(upload.input.type).should.equal('file')
    await upload.read('accept').should.equal('.pdf')
    await upload.read('isMultiple').should.be.false()
    await upload.read('isDisabled').should.be.false()
    // sr-only
    await upload.styleOf('input', 'position').should.equal('absolute')
    await upload.styleOf('input', 'width').should.equal('1px')
    // no list while there is nothing in it
    await upload.read('list').should.be.null()
    await upload.read('queue').should.be.null()
    await upload.attributeOf('status', 'role').should.equal('status')
    // a live region already there, so what goes in it is announced
    await upload.textOf('status').should.equal('')
    // empty, it takes no room
    await the((await upload.boxOf('status')).height).should.equal(0)
    await upload.read('rejected').should.be.undefined()
    await a11yAudit()
  })

  test('acceptsFile, fileKind and formatFileSize, which it filters and labels with', async function () {
    const pdf = file('CV.PDF', 1, 'application/pdf')
    await the(acceptsFile(pdf, '.pdf')).should.be.true()
    await the(acceptsFile(pdf, 'image/*, application/pdf')).should.be.true()
    await the(acceptsFile(pdf, 'image/*')).should.be.false()
    // an empty list takes every file
    await the(acceptsFile(pdf, '')).should.be.true()
    await the(acceptsFile(photo(), 'image/*')).should.be.true()
    await the(fileKind('archive.tar.gz')).should.equal('GZ')
    await the(fileKind('README')).should.equal('FILE')
    await the(fileKind('.env')).should.equal('FILE')
    // the word for no extension is an argument
    await the(fileKind('README', 'ملف')).should.equal('ملف')
    await the(formatFileSize(920)).should.equal('920 bytes')
    await the(formatFileSize(184_320)).should.equal('184.3 kB')
    await the(formatFileSize(1_240_000)).should.equal('1.2 MB')
    await the(formatFileSize(1_240_000, 'de')).should.equal('1,2 MB')
    await render(<template><FileUpload @accept="image/*, application/pdf" /></template>)
    await the(new UploadParts().accept).should.equal('image/*, application/pdf')
    await a11yAudit()
  })

  test('acceptsFile: a list with no pattern takes every file, and so does */*', async function () {
    const pdf = file('cv.pdf', 1, 'application/pdf')
    await the(acceptsFile(pdf, ' , ')).should.be.true()
    await the(acceptsFile(pdf, '*/*')).should.be.true()
    await the(acceptsFile(file('README', 1, ''), '*/*')).should.be.true()
    await the(acceptsFile(pdf, '.png, ')).should.be.false()
  })

  test('formatFileSize: a size that rounds to 1,000 goes to the next unit', async function () {
    await the(formatFileSize(999_999)).should.equal('1 MB')
    await the(formatFileSize(999_949)).should.equal('999.9 kB')
    await the(formatFileSize(999)).should.equal('999 bytes')
    await the(formatFileSize(5e15)).should.equal('5,000 TB')
  })

  test('each kind of file has its icon: from its image, video or audio type, else its extension', async function () {
    const icons: [name: string, type: string, icon: IconNode][] = [
      ['voice.mp4', 'audio/mp4', FileAudio],
      ['shot', 'image/x-raw', FileImage],
      ['shot.heic', '', FileImage],
      ['clip', 'video/mp4', FileVideo],
      ['clip.mov', '', FileVideo],
      ['song.mp3', '', FileAudio],
      ['logs.TGZ', '', FileArchive],
      ['sums.xlsx', '', FileSpreadsheet],
      ['sums', 'text/csv', FileSpreadsheet],
      ['notes.md', '', FileText],
      ['notes', 'text/plain', FileText],
      ['cv', 'application/pdf', FileText],
      ['data.bin', 'application/octet-stream', FileIcon],
      ['zip', '', FileIcon],
    ]
    const values = icons.map(([name, type]) => file(name, 1, type))
    await render(
      <template>
        <FileUpload @multiple={{true}} @defaultValue={{values}} @previewOf={{noPreview}} />
        <div data-test-icons>{{#each icons as |entry|}}<Icon
              @icon={{get entry "2"}}
            />{{/each}}</div>
      </template>,
    )
    const upload = new UploadParts()
    const expected = [...fixture('icons').element.querySelectorAll('svg')]
    for (const [index, [name]] of icons.entries()) {
      await the(upload.iconOf(name).innerHTML).should.equal(expected[index]!.innerHTML)
    }
  })

  test('one file: a choice is listed as an Item, and the next replaces it', async function () {
    const changes: string[][] = []
    const change = (files: File[]) => changes.push(files.map(f => f.name))
    await render(<template><FileUpload @name="resume" @onValueChange={{change}} /></template>)
    const upload = new UploadParts('resume')

    await upload.select(file('cv.pdf', 184_320, 'application/pdf'))
    await upload.read('files').should.eql(['cv.pdf'])
    await the(changes).should.eql([['cv.pdf']])
    const cv = upload.file('cv.pdf')
    await cv.read('state').should.equal('done')
    await cv.read('details').should.equal('PDF · 184.3 kB')
    await cv.read('variant').should.equal('outline')
    await cv.read('size').should.equal('sm')
    // a PDF shows an icon
    await cv.read('hasPreview').should.be.false()
    // the media is the Item's image box
    await cv.read('mediaVariant').should.equal('image')
    await cv.attributeOf('element', 'role').should.equal('listitem')
    await upload.attributeOf(upload.list!, 'role').should.equal('list')
    await upload.classesOf(upload.list!).should.include('jn-item-group')
    await the(cv.removeButton.label).should.equal('Remove cv.pdf')
    await cv.styleOf('media', 'background-color').should.equal(resolved('var(--muted)'))

    await upload.select(file('cv-2026.pdf', 2_400_000, 'application/pdf'))
    // a new choice replaces the file
    await upload.read('files').should.eql(['cv-2026.pdf'])
    await the(upload.file('cv-2026.pdf').details).should.equal('PDF · 2.4 MB')
    await the(changes).should.eql([['cv.pdf'], ['cv-2026.pdf']])
    await a11yAudit()
  })

  test('many files: choices and drops add up, and @accept turns files away', async function () {
    await render(
      <template><FileUpload @name="samples" @multiple={{true}} @accept="image/*,.pdf" /></template>,
    )
    const upload = new UploadParts('samples')
    await upload.read('isMultiple').should.be.true()
    await upload.attributeOf('element', 'data-multiple').should.not.be.null()
    await upload.read('text').should.equal('Choose files or drag and drop here image/*,.pdf')

    await upload.select(file('note-g.pdf', 96_400, 'application/pdf'))
    await upload.drop(photo(), file('setup.exe', 10, 'application/x-msdownload'))
    await upload.read('files').should.eql(['note-g.pdf', 'photo.png'])
    await upload.read('rejected').should.equal('Not an accepted type: setup.exe')
    // in the status region
    await the(upload.status.contains(upload.queryPart('rejected'))).should.be.true()
    await upload
      .styleOf(upload.queryPart('rejected'), 'color')
      .should.equal(resolved('var(--destructive)'))
    // pb-5, with a message
    await upload.styleOf('status', 'padding-bottom').should.equal('20px')

    const preview = upload.file('photo.png')
    // an image shows a preview of itself
    await preview.read('hasPreview').should.be.true()
    await the(preview.preview!.startsWith('blob:')).should.be.true()
    await upload.attributeOf(upload.imageOf('photo.png'), 'alt').should.equal('')

    await upload.select(file('sketch.svg', 400, 'image/svg+xml'))
    await upload.read('files').should.eql(['note-g.pdf', 'photo.png', 'sketch.svg'])
    // a choice clears the last drop’s message
    await upload.read('rejected').should.be.undefined()
    await a11yAudit()
  })

  test('the file picker’s “All files” lets anything through, so a choice is filtered and named too', async function () {
    await render(<template><FileUpload @multiple={{true}} @accept=".pdf" /></template>)
    const upload = new UploadParts()
    await upload.select(file('cv.pdf', 10, 'application/pdf'), file('setup.exe', 10, ''))
    await upload.read('files').should.eql(['cv.pdf'])
    await upload.read('rejected').should.equal('Not an accepted type: setup.exe')
    await upload.select(file('notes.pdf', 10, 'application/pdf'))
    // the next choice starts afresh
    await upload.read('rejected').should.be.undefined()
    await a11yAudit()
  })

  test('one file: a drop or choice of several takes the first, and names the rest as left out', async function () {
    await render(<template><FileUpload @name="resume" @accept=".pdf" /></template>)
    const upload = new UploadParts('resume')
    await upload.drop(
      file('a.pdf', 10, 'application/pdf'),
      file('b.pdf', 10, 'application/pdf'),
      file('c.pdf', 10, 'application/pdf'),
    )
    await upload.read('files').should.eql(['a.pdf'])
    await upload.read('leftOut').should.equal('One file at a time; left out: b.pdf, c.pdf')
    await upload.read('rejected').should.be.undefined()
    // in the status region
    await the(upload.status.contains(upload.queryPart('left-out'))).should.be.true()

    await upload.drop(file('setup.exe', 10, ''), file('d.pdf', 10, 'application/pdf'))
    // the first is turned away, so nothing is taken
    await upload.read('files').should.eql(['a.pdf'])
    await upload.read('rejected').should.equal('Not an accepted type: setup.exe')
    await upload.read('leftOut').should.equal('One file at a time; left out: d.pdf')

    // A picker without `multiple` gives one file; a script (or a test) can still give several.
    await upload.change(file('e.pdf', 10, 'application/pdf'), file('f.pdf', 10, 'application/pdf'))
    await upload.read('files').should.eql(['e.pdf'])
    await upload.read('leftOut').should.equal('One file at a time; left out: f.pdf')
    await upload.read('rejected').should.be.undefined()
    await a11yAudit()
  })

  test('dragging files over the zone turns it --primary and says so', async function () {
    await render(<template><FileUpload @multiple={{true}} /></template>)
    const upload = new UploadParts()
    await upload.drag(photo())
    await upload.read('isDragging').should.be.true()
    await upload.read('text').should.equal('Drop to add')
    await transitioned(upload.dropzone)
    await upload.styleOf('dropzone', 'border-top-color').should.equal(resolved('var(--primary)'))
    await upload.leave()
    await upload.read('isDragging').should.be.false()
    await upload.read('text').should.equal('Choose files or drag and drop here')
    await upload.drag(photo())
    await upload.drop(photo())
    // a drop ends the drag
    await upload.read('isDragging').should.be.false()
    await upload.read('files').should.eql(['photo.png'])
    await a11yAudit()
  })

  test('controlled and uncontrolled', async function () {
    class State {
      @tracked files: File[] = [file('a.txt', 10, 'text/plain')]
    }
    const state = new State()
    const heard: string[][] = []
    const keep = (files: File[]) => {
      heard.push(files.map(f => f.name))
      state.files = files
    }
    const ignore = (files: File[]) => heard.push(files.map(f => f.name))
    const start = [file('b.txt', 10, 'text/plain')]
    await render(
      <template>
        <FileUpload
          @name="controlled"
          @multiple={{true}}
          @value={{state.files}}
          @onValueChange={{keep}}
        />
        <FileUpload
          @name="refused"
          @multiple={{true}}
          @value={{state.files}}
          @onValueChange={{ignore}}
        />
        <FileUpload @name="uncontrolled" @multiple={{true}} @defaultValue={{start}} />
      </template>,
    )
    const controlled = new UploadParts('controlled')
    const refused = new UploadParts('refused')
    const uncontrolled = new UploadParts('uncontrolled')
    await controlled.read('files').should.eql(['a.txt'])
    await uncontrolled.read('files').should.eql(['b.txt'])

    await refused.select(file('c.txt', 10, 'text/plain'))
    await the(heard).should.eql([['a.txt', 'c.txt']])
    // controlled: it shows @value, whatever it heard
    await the(refused.files).should.eql(['a.txt'])

    await controlled.select(file('d.txt', 10, 'text/plain'))
    await controlled.read('files').should.eql(['a.txt', 'd.txt'])
    // both follow the shared value
    await the(refused.files).should.eql(['a.txt', 'd.txt'])
    state.files = []
    await rerender()
    await controlled.read('files').should.eql([])

    await uncontrolled.remove('b.txt')
    await uncontrolled.read('files').should.eql([])
    await a11yAudit()
  })

  test('removing a file moves focus to the row that takes its place, then to the input', async function () {
    const start = [
      file('one.txt', 1, 'text/plain'),
      file('two.txt', 2, 'text/plain'),
      file('three.txt', 3, 'text/plain'),
    ]
    await render(<template><FileUpload @multiple={{true}} @defaultValue={{start}} /></template>)
    const upload = new UploadParts()

    await upload.remove('two.txt')
    await upload.read('files').should.eql(['one.txt', 'three.txt'])
    await upload.file('three.txt').removeButton.isFocusedAt().should.be.true()
    await upload.remove('three.txt')
    // the row before, at the end
    await upload.file('one.txt').removeButton.isFocusedAt().should.be.true()
    await upload.remove('one.txt')
    // the input, once the list is empty
    await upload.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('Tab reaches the input, which rings the zone, then each remove button', async function () {
    const start = [file('one.txt', 1, 'text/plain'), file('two.txt', 2, 'text/plain')]
    await render(<template><FileUpload @multiple={{true}} @defaultValue={{start}} /></template>)
    const upload = new UploadParts()
    const order = tabOrder(upload.element)
    const expected = [
      upload.input,
      upload.file('one.txt').removeButton.element,
      upload.file('two.txt').removeButton.element,
    ]
    // the input, then the remove buttons in order (the same elements, not equal ones)
    await the(
      order.length === expected.length && order.every((el, i) => el === expected[i]),
    ).should.be.true()
    await tab()
    await upload.read('isFocused').should.be.true()
    await transitioned(upload.dropzone)
    // has-[:focus-visible]:ring-3
    await upload.styleOf('dropzone', 'box-shadow').should.not.equal('none')
    await upload.styleOf('dropzone', 'border-top-color').should.equal(resolved('var(--ring)'))
    await tab()
    await upload.file('one.txt').removeButton.isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('@upload: each file is queued with a Progress bar, then listed as what it resolved to', async function () {
    const uploads = new Uploads()
    const values: unknown[][] = []
    const change = (value: unknown[]) => values.push(value)
    await render(
      <template>
        <FileUpload
          @name="attachments"
          @multiple={{true}}
          @upload={{uploads.upload}}
          @onValueChange={{change}}
        />
      </template>,
    )
    const upload = new UploadParts('attachments')

    await upload.select(file('notes.txt', 1_200, 'text/plain'), photo())
    await upload.read('uploading').should.eql(['notes.txt', 'photo.png'])
    await upload.read('files').should.eql([])
    await upload.read('isUploading').should.be.true()
    await upload.attributeOf('element', 'data-uploading').should.not.be.null()
    await upload.attributeOf('element', 'aria-busy').should.be.null()
    // the queue is busy, not the whole
    await upload.attributeOf(upload.queue!, 'aria-busy').should.equal('true')
    const notes = upload.file('notes.txt')
    await notes.read('state').should.equal('uploading')
    await notes.read('details').should.equal('TXT · 1.2 kB')
    await notes.read('progress').should.equal(0)
    await the(notes.progressBar.label).should.equal('Uploading notes.txt')
    // an upload runs to its end
    await notes.read('canRemove').should.be.false()
    // an image previews while it uploads
    await the(upload.file('photo.png').hasPreview).should.be.true()
    await upload.attributeOf(upload.queue!, 'role').should.equal('list')
    await a11yAudit()

    await uploads.progress('notes.txt', 40)
    await notes.read('progress').should.equal(40)
    await the(notes.progressBar.valueText).should.equal('40%')
    const bar = await notes.progressBar.boxOf()
    const row = await notes.boxOf()
    // the bar runs across the foot of the row
    await the(bar.width).should.be.above(row.width * 0.8)

    await uploads.resolve('notes.txt', { id: 7, name: 'notes.txt', size: 1_200 })
    // listed as the record it resolved to
    await upload.read('files').should.eql(['notes.txt'])
    await upload.read('uploading').should.eql(['photo.png'])
    await the(values).should.eql([[{ id: 7, name: 'notes.txt', size: 1_200 }]])
    await the(upload.file('notes.txt').details).should.equal('TXT · 1.2 kB')

    await uploads.resolve('photo.png', { id: 8, name: 'photo.png' })
    await upload.read('files').should.eql(['notes.txt', 'photo.png'])
    await upload.read('isUploading').should.be.false()
    await upload.attributeOf('element', 'data-uploading').should.be.null()
    await upload.read('queue').should.be.null()
    // a record with no size
    await the(upload.file('photo.png').details).should.equal('PNG')
    await a11yAudit()
  })

  test('a failed upload shows its error, and can be retried or removed', async function () {
    const uploads = new Uploads()
    await render(<template><FileUpload @multiple={{true}} @upload={{uploads.upload}} /></template>)
    const upload = new UploadParts()
    await upload.select(file('huge.mov', 2_000_000, 'video/quicktime'), file('b.txt', 2, ''))
    await uploads.reject('huge.mov', new Error('Too large for this demo'))
    await uploads.reject('b.txt', undefined)
    await upload.read('failed').should.eql(['huge.mov', 'b.txt'])
    await upload.read('isUploading').should.be.false()
    const huge = upload.file('huge.mov')
    await huge.read('state').should.equal('error')
    await huge.read('details').should.equal('Too large for this demo')
    // without a message
    await the(upload.file('b.txt').details).should.equal('Upload failed')
    await the(huge.retryButton.label).should.equal('Retry huge.mov')
    await the(huge.removeButton.label).should.equal('Remove huge.mov')
    await huge.read('progress').should.be.null()
    // in --destructive
    await huge
      .styleOf(huge.part('description'), 'color')
      .should.equal(resolved('var(--destructive)'))
    await a11yAudit()

    await huge.retryButton.locate().focus()
    await upload.retry('huge.mov')
    // uploading again
    await upload.read('uploading').should.eql(['huge.mov'])
    // its buttons go while it uploads
    await huge.read('canRemove').should.be.false()
    // so focus moves to the next row’s Retry, not to <body>
    await upload.file('b.txt').retryButton.isFocusedAt().should.be.true()
    await uploads.resolve('huge.mov', file('huge.mov', 2_000_000, 'video/quicktime'))
    await upload.read('files').should.eql(['huge.mov'])

    await upload.remove('b.txt')
    await upload.read('failed').should.eql([])
    // focus moves to a remove button that is left
    await upload.file('huge.mov').removeButton.isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('Retry moves focus to the nearest failed row’s Retry, then to the input', async function () {
    const uploads = new Uploads()
    await render(<template><FileUpload @multiple={{true}} @upload={{uploads.upload}} /></template>)
    const upload = new UploadParts()
    await upload.select(
      file('a.txt', 1, 'text/plain'),
      file('b.txt', 1, 'text/plain'),
      file('c.txt', 1, 'text/plain'),
    )
    for (const name of ['a.txt', 'b.txt', 'c.txt']) await uploads.reject(name, 'Offline')
    await upload.read('failed').should.eql(['a.txt', 'b.txt', 'c.txt'])

    await upload.file('b.txt').retryButton.locate().focus()
    await upload.retry('b.txt')
    // the row after it
    await upload.file('c.txt').retryButton.isFocusedAt().should.be.true()
    await upload.retry('c.txt')
    // the row before it, at the end
    await upload.file('a.txt').retryButton.isFocusedAt().should.be.true()
    await upload.retry('a.txt')
    await upload.read('uploading').should.eql(['a.txt', 'b.txt', 'c.txt'])
    // the input, once no row has a button
    await upload.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('a row stays put while others change, so its focus and its preview do', async function () {
    const uploads = new Uploads()
    const start = [photo()]
    await render(
      <template>
        <FileUpload @multiple={{true}} @defaultValue={{start}} @upload={{uploads.upload}} />
      </template>,
    )
    const upload = new UploadParts()
    const row = upload.file('photo.png').element
    const image = upload.imageOf('photo.png')
    const remove = upload.file('photo.png').removeButton
    await remove.locate().focus()
    await upload.select(file('notes.txt', 10, 'text/plain'))
    await uploads.resolve('notes.txt', file('notes.txt', 10, 'text/plain'))
    await upload.read('files').should.eql(['photo.png', 'notes.txt'])
    // the same row
    await the(upload.file('photo.png').element).should.equal(row)
    // and image
    await upload.read('imageOf', 'photo.png').should.equal(image)
    // focus stays on its remove button
    await remove.isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('@disabled: the input is disabled, drops are ignored and nothing can be removed', async function () {
    const start = [file('cv.pdf', 10, 'application/pdf')]
    await render(<template><FileUpload @disabled={{true}} @defaultValue={{start}} /></template>)
    const upload = new UploadParts()
    await upload.read('isDisabled').should.be.true()
    await upload.attributeOf('element', 'data-disabled').should.not.be.null()
    await upload.styleOf('dropzone', 'opacity').should.equal('0.5')
    await the(upload.file('cv.pdf').canRemove).should.be.false()
    await upload.drag(photo())
    await upload.read('isDragging').should.be.false()
    await upload.drop(photo())
    await upload.read('files').should.eql(['cv.pdf'])
    await upload.read('rejected').should.be.undefined()
    await a11yAudit()
  })

  test('@disabled: a failed upload shows neither Retry nor remove, and u.retry does nothing', async function () {
    class State {
      @tracked disabled = false
    }
    const state = new State()
    const uploads = new Uploads()
    await render(
      <template>
        <FileUpload @upload={{uploads.upload}} @disabled={{state.disabled}} as |u|>
          <u.Dropzone />
          <u.Queue />
          {{#each u.uploads as |entry|}}
            <button type="button" data-test-retry {{on "click" (fn u.retry entry)}}>Again</button>
          {{/each}}
        </FileUpload>
      </template>,
    )
    const upload = new UploadParts()
    await upload.select(file('cv.pdf', 10, 'application/pdf'))
    await uploads.reject('cv.pdf', 'Offline')
    await the(upload.file('cv.pdf').canRemove).should.be.true()
    state.disabled = true
    await rerender()
    const cv = upload.file('cv.pdf')
    // no remove button
    await cv.read('canRemove').should.be.false()
    // and no Retry
    await the(cv.retryButton.exists).should.be.false()
    await fixture('retry').locate().click()
    // still failed: a disabled upload retries nothing
    await upload.read('failed').should.eql(['cv.pdf'])
    await a11yAudit()
  })

  test('in a Field: @id, @invalid and @describedBy reach the input', async function () {
    await render(
      <template>
        <Field @invalid={{true}}>
          <FieldLabel for="resume-input">Résumé</FieldLabel>
          <FileUpload
            @id="resume-input"
            @label="Résumé"
            @invalid={{true}}
            @required={{true}}
            @describedBy="resume-hint"
          />
          <FieldDescription id="resume-hint">A PDF, up to 5 MB.</FieldDescription>
        </Field>
      </template>,
    )
    const upload = new UploadParts()
    await upload.attributeOf('input', 'id').should.equal('resume-input')
    await upload.attributeOf('input', 'aria-label').should.equal('Résumé')
    await upload.attributeOf('input', 'aria-invalid').should.equal('true')
    await upload.attributeOf('input', 'aria-describedby').should.equal('resume-hint')
    await the(upload.input.required).should.be.true()
    // @label names it, not the zone's text
    await upload.read('label').should.equal('Résumé')
    await upload.attributeOf('dropzone', 'data-invalid').should.not.be.null()
    await upload
      .styleOf('dropzone', 'border-top-color')
      .should.equal(resolved('var(--destructive)'))
    await a11yAudit()
  })

  test('the yielded u.remove, u.retry and u.isUploading', async function () {
    const uploads = new Uploads()
    const start = [file('kept.txt', 1, 'text/plain')]
    await render(
      <template>
        <FileUpload @multiple={{true}} @upload={{uploads.upload}} @defaultValue={{start}} as |u|>
          <u.Dropzone />
          <u.List />
          <u.Queue />
          <p data-test-busy>{{if u.isUploading "Uploading…" "Idle"}}</p>
          {{#each u.files as |entry|}}
            <button type="button" data-test-drop {{on "click" (fn u.remove entry.value)}}>
              Drop
              {{entry.name}}
            </button>
          {{/each}}
          {{#each u.uploads as |entry|}}
            <button type="button" data-test-again {{on "click" (fn u.retry entry)}}>
              Again
              {{entry.name}}
            </button>
          {{/each}}
        </FileUpload>
      </template>,
    )
    const upload = new UploadParts()
    await fixture('busy').textOf().should.equal('Idle')
    await fixture('drop').locate().click()
    // u.remove takes a value out
    await upload.read('files').should.eql([])

    await upload.select(file('notes.txt', 1, 'text/plain'))
    await fixture('busy').textOf().should.equal('Uploading…')
    await fixture('again').locate().click()
    // u.retry leaves a running upload alone
    await upload.read('uploading').should.eql(['notes.txt'])
    await uploads.reject('notes.txt', 'Offline')
    await fixture('busy').textOf().should.equal('Idle')
    await fixture('again').locate().click()
    // and sends a failed one again
    await upload.read('uploading').should.eql(['notes.txt'])
    // focus stays on a button that is still there
    await fixture('again').isFocusedAt().should.be.true()
    await uploads.resolve('notes.txt', 'notes.txt')
    await upload.read('files').should.eql(['notes.txt'])
    await a11yAudit()
  })

  test('one file, with @upload: a new choice replaces the one uploading, which leaves the queue', async function () {
    const uploads = new Uploads()
    const queue = new Queue({ name: 'resume', fileQueue: undefined as never })
    const values: unknown[][] = []
    const change = (value: unknown[]) => values.push(value)
    await render(
      <template>
        <FileUpload @queue={{queue}} @upload={{uploads.upload}} @onValueChange={{change}} />
      </template>,
    )
    const upload = new UploadParts()
    await upload.select(photo())
    const preview = upload.file('photo.png').preview!
    await the(await loads(preview)).should.be.true()
    await the(queue.files.map(f => f.name)).should.eql(['photo.png'])

    await upload.select(file('cv.pdf', 10, 'application/pdf'))
    // the new file replaces it
    await upload.read('uploading').should.eql(['cv.pdf'])
    // and the old one leaves ember-file-upload's queue
    await the(queue.files.map(f => f.name)).should.eql(['cv.pdf'])
    // its preview is revoked
    await the(await loads(preview)).should.be.false()

    await uploads.resolve('photo.png', 'photo.png')
    // what the replaced upload resolves to is dropped
    await the(values).should.eql([])
    await upload.read('uploading').should.eql(['cv.pdf'])
    await uploads.resolve('cv.pdf', 'cv.pdf')
    await upload.read('files').should.eql(['cv.pdf'])
    await the(values).should.eql([['cv.pdf']])
    await the(queue.files).should.eql([])
    await a11yAudit()
  })

  test('@upload gets a signal, aborted when its file is replaced or the component goes', async function () {
    const uploads = new Uploads()
    await render(<template><FileUpload @upload={{uploads.upload}} /></template>)
    const upload = new UploadParts()
    await upload.select(file('a.txt', 1, 'text/plain'))
    const first = uploads.signals.get('a.txt')!
    // a running upload’s signal is live
    await the(first.aborted).should.be.false()

    await upload.select(file('b.txt', 1, 'text/plain'))
    // replacing its file aborts it
    await the(first.aborted).should.be.true()

    await uploads.reject('b.txt', 'Offline')
    await upload.retry('b.txt')
    const retried = uploads.signals.get('b.txt')!
    // a retry gets a live signal of its own
    await the(retried.aborted).should.be.false()

    await clearRender()
    // the component going aborts what is still uploading
    await the(retried.aborted).should.be.true()
  })

  test('controlled: a removal the caller refuses keeps the row’s preview', async function () {
    const kept = [photo()]
    const heard: string[][] = []
    const ignore = (files: File[]) => heard.push(files.map(f => f.name))
    await render(
      <template>
        <FileUpload @multiple={{true}} @value={{kept}} @onValueChange={{ignore}} />
      </template>,
    )
    const upload = new UploadParts()
    const preview = upload.file('photo.png').preview!
    await upload.remove('photo.png')
    await the(heard).should.eql([[]])
    // the caller kept it
    await upload.read('files').should.eql(['photo.png'])
    await the(upload.file('photo.png').preview).should.equal(preview)
    // and its preview still loads
    await the(await loads(preview)).should.be.true()
    await a11yAudit()
  })

  test('a block lays the parts out; the zone takes a block of its own', async function () {
    const uploads = new Uploads()
    const start = [file('kept.txt', 1, 'text/plain')]
    await render(
      <template>
        <FileUpload
          @name="custom"
          @multiple={{true}}
          @upload={{uploads.upload}}
          @defaultValue={{start}}
          as |u|
        >
          <u.Queue class="order-first" />
          <u.Dropzone class="min-h-40" as |zone|>
            {{if zone.isDragging "Let go" "Add attachments"}}
          </u.Dropzone>
          <p data-test-count>{{u.files.length}} kept, {{u.uploads.length}} uploading</p>
          <u.List />
          <button type="button" data-test-clear {{on "click" u.clear}}>Clear</button>
        </FileUpload>
      </template>,
    )
    const upload = new UploadParts('custom')
    await upload.read('text').should.equal('Add attachments')
    // the caller’s class goes on the zone
    await upload.classesOf('dropzone').should.include('min-h-40')
    await upload.drag(photo())
    await upload.read('text').should.equal('Let go')
    await upload.drop(photo())
    await fixture('count').textOf().should.equal('1 kept, 1 uploading')
    await upload.classesOf('queue').should.include('order-first')
    await uploads.resolve('photo.png', 'photo.png')
    await fixture('count').textOf().should.equal('2 kept, 0 uploading')
    // a string names itself
    await upload.read('files').should.eql(['kept.txt', 'photo.png'])
    await fixture('clear').locate().click()
    // u.clear empties the list
    await upload.read('files').should.eql([])
    await a11yAudit()
  })

  test('@queue: the files go into the queue it is given', async function () {
    const uploads = new Uploads()
    const queue = new Queue({ name: 'photos', fileQueue: undefined as never })
    await render(<template><FileUpload @queue={{queue}} @upload={{uploads.upload}} /></template>)
    const upload = new UploadParts()
    await upload.select(photo())
    // in ember-file-upload's queue while it uploads
    await the(queue.files.map(f => f.name)).should.eql(['photo.png'])
    await uploads.resolve('photo.png', 'photo.png')
    // and out of it once done
    await the(queue.files).should.eql([])
    await a11yAudit()
  })

  test('the upload queue’s strings are arguments', async function () {
    const uploads = new Uploads()
    const retryLabel = (name: string) => `Réessayer ${name}`
    const progressLabel = (name: string) => `Envoi de ${name}`
    const leftOutLabel = (names: string[]) => `Un seul fichier ; ignoré : ${names.join(', ')}`
    await render(
      <template>
        <FileUpload
          @upload={{uploads.upload}}
          @dropLabel="Déposez pour ajouter"
          @retryLabel={{retryLabel}}
          @progressLabel={{progressLabel}}
          @uploadFailedLabel="Échec de l’envoi"
          @unknownKindLabel="FICHIER"
          @leftOutLabel={{leftOutLabel}}
        />
      </template>,
    )
    const upload = new UploadParts()
    await upload.drag(photo())
    await upload.read('text').should.equal('Déposez pour ajouter')
    await upload.leave()

    await upload.drop(file('LISEZMOI', 10, ''), file('b.txt', 10, 'text/plain'))
    await upload.read('leftOut').should.equal('Un seul fichier ; ignoré : b.txt')
    const readme = upload.file('LISEZMOI')
    // a file with no extension
    await the(readme.details).should.equal('FICHIER · 10 bytes')
    await the(readme.progressBar.label).should.equal('Envoi de LISEZMOI')
    await uploads.reject('LISEZMOI', undefined)
    await the(readme.details).should.equal('Échec de l’envoi')
    await the(readme.retryButton.label).should.equal('Réessayer LISEZMOI')
    await a11yAudit()
  })

  test('its strings and how it names, sizes and previews values are arguments', async function () {
    interface Doc {
      title: string
      bytes: number
      thumb?: string
    }
    const docs: Doc[] = [{ title: 'Spec', bytes: 2048, thumb: 'data:image/png;base64,AAAA' }]
    const nameOf = (doc: Doc) => doc.title
    const sizeOf = (doc: Doc) => doc.bytes
    const previewOf = (doc: Doc) => doc.thumb
    const removeLabel = (name: string) => `Supprimer ${name}`
    const rejectedLabel = (names: string[]) => `Refusé : ${names.join(', ')}`
    await render(
      <template>
        <FileUpload
          @accept=".pdf"
          @defaultValue={{docs}}
          @nameOf={{nameOf}}
          @sizeOf={{sizeOf}}
          @previewOf={{previewOf}}
          @locale="fr"
          @prompt="Choisir un fichier"
          @hint="ou le déposer ici"
          @description="PDF, 5 Mo au plus"
          @removeLabel={{removeLabel}}
          @rejectedLabel={{rejectedLabel}}
        />
      </template>,
    )
    const upload = new UploadParts()
    await upload.read('text').should.equal('Choisir un fichier ou le déposer ici PDF, 5 Mo au plus')
    const spec = upload.file('Spec')
    await the(spec.details).should.equal('FILE · 2 ko')
    await the(spec.preview).should.equal('data:image/png;base64,AAAA')
    await the(spec.removeButton.label).should.equal('Supprimer Spec')
    await upload.drop(file('a.txt', 1, 'text/plain'))
    await upload.read('rejected').should.equal('Refusé : a.txt')
    await a11yAudit()
  })

  test('RTL: the parts flip, and a Progress bar fills from the inline start', async function () {
    const uploads = new Uploads()
    const start = [file('cv.pdf', 10, 'application/pdf')]
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 360px">
            <FileUpload
              @multiple={{true}}
              @defaultValue={{start}}
              @upload={{uploads.upload}}
              @prompt="اختر الملفات"
              @hint="أو اسحبها وأفلتها هنا"
            />
          </div>
        </DirectionProvider>
      </template>,
    )
    const upload = new UploadParts()
    await upload.styleOf('element', 'direction').should.equal('rtl')
    const cv = upload.file('cv.pdf')
    const row = await cv.boxOf()
    const media = await cv.boxOf('media')
    const remove = await cv.removeButton.boxOf()
    // the media at the right, the remove button at the left
    await the(media.right).should.be.above(remove.right)
    // the media starts the row from the right
    await the(row.right - media.right).should.be.below(16)

    await upload.select(file('notes.txt', 10, 'text/plain'))
    await uploads.progress('notes.txt', 25)
    const bar = upload.file('notes.txt').progressBar
    await transitioned(bar.indicator)
    const track = await bar.boxOf()
    const fill = await bar.boxOf('indicator')
    // The indicator is the track's width, moved back by what's left to do (and clipped): right
    // to left, its visible quarter is the track's right-hand quarter.
    // the fill starts at the right
    await the(Math.abs(fill.left - (track.right - track.width * 0.25))).should.be.below(1)
    await a11yAudit()
  })
})

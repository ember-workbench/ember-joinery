import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { array, fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { isDestroying } from '@ember/destroyable'
import type { TOC } from '@ember/component/template-only'
import {
  Crop,
  FlipHorizontal2,
  FlipVertical2,
  ListRestart,
  MoveUpRight,
  Pencil,
  Redo2,
  RotateCcw,
  RotateCw,
  Save,
  Trash2,
  Type,
  Undo2,
} from 'lucide'
import { elementRef } from '@ember-joinery/primitives/gesture'
import {
  CROP_HANDLES,
  CROP_RATIOS,
  addMark,
  afterImageEditRender,
  afterRenderOf,
  canRedo,
  canUndo,
  createImageEdit,
  flipImage,
  isEdited,
  loadEditImage,
  markAt,
  markBounds,
  markOf,
  markSizes,
  moveMark,
  orientedSize,
  paintImageEdit,
  placeRect,
  placeMark,
  pushHistory,
  redoHistory,
  removeMark,
  renderImageEdit,
  resizeCrop,
  rotateImage,
  setCrop,
  setCropRatio,
  setImageFilter,
  sizeImageStage,
  startHistory,
  undoHistory,
  updateMark,
  type CropHandle,
  type CropRatio,
  type CropRect,
  type EditHistory,
  type EditPoint,
  type ImageEdit,
  type ImageFilter,
  type ImageMark,
  type NewImageMark,
} from '@ember-joinery/primitives/image-edit'
import { idFor } from '@ember-joinery/primitives/id'
import { t, translate, type Message } from '@ember-joinery/primitives/i18n'
import { visuallyHidden } from '@ember-joinery/primitives/visually-hidden'
import Alert from './alert.gts'
import Button from './button.gts'
import Icon, { type IconNode } from './icon.gts'
import { asInput } from './input.gts'
import { asLabel } from './label.gts'
import NativeSelect from './native-select.gts'
import PanZoom from './pan-zoom.gts'
import Slider from './slider.gts'
import Spinner from './spinner.gts'
import Toggle from './toggle.gts'
import Toolbar from './toolbar.gts'
import { messages } from '../messages.ts'

export type { ImageEdit } from '@ember-joinery/primitives/image-edit'

/** What a press or a drag on the image does: crop it, or add a mark. */
export type ImageEditorTool = 'crop' | 'draw' | 'arrow' | 'text'

/** The colour of new marks when `@color` is not given. */
const DEFAULT_COLOR = '#e11d48'

/** How far, in CSS pixels, a pointer moves before a press becomes a drag. */
const DRAG_THRESHOLD = 3

/** How far, in pixels of the image, a click can miss a mark and still pick it. */
const HIT_SLOP = 6

export interface ImageEditorSignature {
  Args: {
    /** The image to edit: a URL (same-origin, or served with CORS) or a `Blob`, such as a `File`. */
    src?: string | Blob
    /** Called with the edited image when the user presses Save. */
    onSave?: (image: Blob) => void
    /** The type Save encodes, such as `image/jpeg`. Default `image/png`. */
    type?: string
    /** The quality of a lossy type, from 0 to 1. The browser's default when not given. */
    quality?: number
    /** The colour of new marks: a CSS colour. Default a red, `#e11d48`. */
    color?: string
    /** The alt text of the image. Default "The image you edit". */
    alt?: string
    /** Its accessible name. Default "Image editor". */
    label?: string
    /** Its name, for `ImageEditorHarness` (`data-test-jn-name`). */
    name?: string
  }
  Element: HTMLDivElement
}

/** An image that loaded, with the source it came from. */
interface Loaded {
  src: string | Blob
  image?: HTMLImageElement
}

/** A press on the image that may become a drag. */
interface Press {
  kind: 'crop' | 'mark' | 'draw' | 'arrow' | 'text'
  handle?: CropHandle
  id?: number
  start: ImageEdit
  from: EditPoint
  clientX: number
  clientY: number
  pointerId: number
  moved: boolean
}

const HANDLE_LABELS: Record<CropHandle, Message> = {
  n: messages.imageEditorHandleN,
  ne: messages.imageEditorHandleNe,
  e: messages.imageEditorHandleE,
  se: messages.imageEditorHandleSe,
  s: messages.imageEditorHandleS,
  sw: messages.imageEditorHandleSw,
  w: messages.imageEditorHandleW,
  nw: messages.imageEditorHandleNw,
  move: messages.imageEditorMoveCrop,
}

const TOOLS: { tool: ImageEditorTool; icon: IconNode; label: Message }[] = [
  { tool: 'crop', icon: Crop, label: messages.imageEditorCrop },
  { tool: 'draw', icon: Pencil, label: messages.imageEditorDraw },
  { tool: 'arrow', icon: MoveUpRight, label: messages.imageEditorArrow },
  { tool: 'text', icon: Type, label: messages.imageEditorText },
]

const MARK_NAMES: Record<ImageMark['kind'], Message> = {
  draw: messages.imageEditorMarkDraw,
  arrow: messages.imageEditorMarkArrow,
  text: messages.imageEditorMarkText,
}

/** The move an arrow key asks for, in pixels, or `undefined` for another key. */
function arrowDelta(event: KeyboardEvent): [number, number] | undefined {
  const step = event.shiftKey ? 10 : 1
  switch (event.key) {
    case 'ArrowLeft':
      return [-step, 0]
    case 'ArrowRight':
      return [step, 0]
    case 'ArrowUp':
      return [0, -step]
    case 'ArrowDown':
      return [0, step]
    default:
      return undefined
  }
}

/**
 * An image editor: crop (free or to a ratio), rotate, flip, draw, add arrows and text, and
 * change the brightness and contrast, with undo. Save gives the edited image as a `Blob`.
 * Joinery's own: shadcn/ui has no image editor.
 *
 *   <ImageEditor @src={{this.photo}} @onSave={{this.upload}} />
 *
 * Each drag has a way without one (WCAG 2.2 SC 2.5.7): number fields and arrow keys for the
 * crop, a click or a button to add a mark, and arrow keys or number fields to move it. The
 * edits are plain data, from `@ember-joinery/primitives/image-edit`.
 */
export default class ImageEditor extends Component<ImageEditorSignature> {
  @tracked loaded: Loaded | undefined = undefined
  @tracked history: EditHistory<ImageEdit> | undefined = undefined
  /** The edit a drag or a slider shows before it is done, and goes into the history. */
  @tracked draft: ImageEdit | undefined = undefined
  @tracked tool: ImageEditorTool = 'crop'
  @tracked selectedId: number | undefined = undefined
  @tracked announcement = ''
  @tracked saving = false
  /** Counts the images loaded, so the view fits each new one. */
  @tracked loads = 0

  stage: HTMLElement | null = null
  #press: Press | undefined = undefined

  get id(): string {
    return idFor(this, 'root')
  }

  // ----- State ---------------------------------------------------------------------------

  /** `loading`, `ready` or `error`. */
  get status(): 'loading' | 'ready' | 'error' {
    const loaded = this.loaded
    if (!loaded || loaded.src !== this.args.src) return 'loading'
    return loaded.image ? 'ready' : 'error'
  }

  get isReady(): boolean {
    return this.status === 'ready'
  }

  get isError(): boolean {
    return this.status === 'error'
  }

  get image(): HTMLImageElement | undefined {
    return this.isReady ? this.loaded?.image : undefined
  }

  /** The edit the editor shows: the one a drag is making, or the history's. */
  get edit(): ImageEdit | undefined {
    return this.draft ?? this.history?.present
  }

  get size(): { width: number; height: number } {
    return this.edit ? orientedSize(this.edit) : { width: 1, height: 1 }
  }

  get ratio(): CropRatio {
    return this.edit?.ratio ?? 'free'
  }

  get crop(): CropRect {
    return this.edit?.crop ?? { x: 0, y: 0, width: 0, height: 0 }
  }

  get fitKey(): string {
    return `${this.loads}:${this.size.width}x${this.size.height}`
  }

  get canUndo(): boolean {
    return this.history ? canUndo(this.history) : false
  }

  get canRedo(): boolean {
    return this.history ? canRedo(this.history) : false
  }

  get canReset(): boolean {
    return this.history ? isEdited(this.history.present) : false
  }

  get isCropping(): boolean {
    return this.tool === 'crop'
  }

  get color(): string {
    return this.args.color ?? DEFAULT_COLOR
  }

  get alt(): string {
    return this.args.alt ?? translate(this, messages.imageEditorImage)
  }

  get label(): string {
    return this.args.label ?? translate(this, messages.imageEditorLabel)
  }

  get tools(): { tool: ImageEditorTool; icon: IconNode; label: string; pressed: boolean }[] {
    return TOOLS.map(({ tool, icon, label }) => ({
      tool,
      icon,
      label: translate(this, label),
      pressed: this.tool === tool,
    }))
  }

  get handles(): { handle: CropHandle; label: string }[] {
    return CROP_HANDLES.map(handle => ({ handle, label: translate(this, HANDLE_LABELS[handle]) }))
  }

  get ratios(): { value: CropRatio; label: string }[] {
    return CROP_RATIOS.map(value => ({
      value,
      label: value === 'free' ? translate(this, messages.imageEditorRatioFree) : value,
    }))
  }

  /** Each mark, with its name ("Arrow 2": the second arrow) and whether it is selected. */
  get marks(): {
    mark: ImageMark
    name: string
    selected: boolean
    deleteLabel: string
  }[] {
    const counts: Record<string, number> = {}
    return (this.edit?.marks ?? []).map(mark => {
      const number = (counts[mark.kind] = (counts[mark.kind] ?? 0) + 1)
      const name = translate(this, MARK_NAMES[mark.kind], { number })
      return {
        mark,
        name,
        selected: mark.id === this.selectedId,
        deleteLabel: translate(this, messages.imageEditorDeleteMark, { mark: name }),
      }
    })
  }

  get selected(): { mark: ImageMark; name: string; box: CropRect } | undefined {
    const item = this.marks.find(entry => entry.selected)
    return item ? { mark: item.mark, name: item.name, box: this.#markBox(item.mark) } : undefined
  }

  get selectedText(): string | undefined {
    const mark = this.selected?.mark
    return mark?.kind === 'text' ? mark.text : undefined
  }

  get isTextSelected(): boolean {
    return this.selected?.mark.kind === 'text'
  }

  /** The selected mark's box, a little larger, so that a dot or a line has room to grab. */
  #markBox(mark: ImageMark): CropRect {
    const box = markBounds(mark)
    const pad = Math.max(4, Math.round(Math.min(this.size.width, this.size.height) / 100))
    return {
      x: box.x - pad,
      y: box.y - pad,
      width: box.width + pad * 2,
      height: box.height + pad * 2,
    }
  }

  get moveMarkLabel(): string {
    const name = this.selected?.name ?? ''
    return translate(this, messages.imageEditorMoveMark, { mark: name })
  }

  get showMarkBox(): boolean {
    return !this.isCropping && this.selected !== undefined
  }

  get brightness(): number {
    return this.edit?.brightness ?? 0
  }

  get contrast(): number {
    return this.edit?.contrast ?? 0
  }

  brightnessLabel = (): string => translate(this, messages.imageEditorBrightness)
  contrastLabel = (): string => translate(this, messages.imageEditorContrast)

  ids = {
    ratio: idFor(this, 'ratio'),
    x: idFor(this, 'x'),
    y: idFor(this, 'y'),
    width: idFor(this, 'width'),
    height: idFor(this, 'height'),
    markX: idFor(this, 'mark-x'),
    markY: idFor(this, 'mark-y'),
    markText: idFor(this, 'mark-text'),
    handleHelp: idFor(this, 'handle-help'),
    markHelp: idFor(this, 'mark-help'),
    stageHelp: idFor(this, 'stage-help'),
  }

  // ----- Loading -------------------------------------------------------------------------

  /** Loads `src`, unless it is the image already shown. */
  load = (src: string | Blob | undefined): void => {
    if (!src || this.loaded?.src === src) return
    loadEditImage(src).then(
      image => {
        if (isDestroying(this) || this.args.src !== src) return
        this.history = startHistory(createImageEdit(image.naturalWidth, image.naturalHeight))
        this.draft = undefined
        this.selectedId = undefined
        this.loaded = { src, image }
        this.loads++
      },
      () => {
        if (isDestroying(this) || this.args.src !== src) return
        this.loaded = { src }
      },
    )
  }

  // ----- Changes -------------------------------------------------------------------------

  announce(message: Message, values?: Record<string, unknown>): void {
    this.announcement = translate(this, message, values)
  }

  announceCrop(edit: ImageEdit): void {
    this.announce(messages.imageEditorCropState, { ...edit.crop })
  }

  /** Puts `next` in the history. Steps with the same `tag` in a row undo together. */
  commit(next: ImageEdit, tag?: string): void {
    if (!this.history) return
    this.history = pushHistory(this.history, next, tag)
    this.draft = undefined
  }

  /** Changes the present edit with `change`, when there is one. */
  #change(change: (edit: ImageEdit) => ImageEdit, tag?: string): ImageEdit | undefined {
    const edit = this.history?.present
    if (!edit) return undefined
    const next = change(edit)
    this.commit(next, tag)
    return next
  }

  chooseTool = (tool: ImageEditorTool): void => {
    this.tool = tool
  }

  rotateLeft = (): void => {
    if (this.#change(edit => rotateImage(edit, 'left')))
      this.announce(messages.imageEditorRotatedLeft)
  }

  rotateRight = (): void => {
    if (this.#change(edit => rotateImage(edit, 'right')))
      this.announce(messages.imageEditorRotatedRight)
  }

  flipHorizontal = (): void => {
    if (this.#change(edit => flipImage(edit, 'horizontal')))
      this.announce(messages.imageEditorFlippedHorizontal)
  }

  flipVertical = (): void => {
    if (this.#change(edit => flipImage(edit, 'vertical')))
      this.announce(messages.imageEditorFlippedVertical)
  }

  undo = (): void => {
    if (!this.history || !this.canUndo) return
    this.history = undoHistory(this.history)
    this.draft = undefined
    this.announce(messages.imageEditorUndone)
  }

  redo = (): void => {
    if (!this.history || !this.canRedo) return
    this.history = redoHistory(this.history)
    this.draft = undefined
    this.announce(messages.imageEditorRedone)
  }

  reset = (): void => {
    if (!this.canReset) return
    if (this.#change(edit => createImageEdit(edit.width, edit.height))) {
      this.selectedId = undefined
      this.announce(messages.imageEditorWasReset)
    }
  }

  save = async (): Promise<void> => {
    const image = this.image
    const edit = this.history?.present
    if (!image || !edit || this.saving) return
    this.saving = true
    try {
      const blob = await renderImageEdit(image, edit, {
        type: this.args.type ?? 'image/png',
        quality: this.args.quality,
      })
      if (isDestroying(this)) return
      this.args.onSave?.(blob)
      this.announce(messages.imageEditorSaved)
    } finally {
      if (!isDestroying(this)) this.saving = false
    }
  }

  // ----- The crop's fields ---------------------------------------------------------------

  setRatio = (value: string): void => {
    const next = this.#change(edit => setCropRatio(edit, value as CropRatio))
    if (next) this.announceCrop(next)
  }

  setCropField = (key: keyof CropRect, event: Event): void => {
    const input = event.currentTarget as HTMLInputElement
    const value = Number(input.value)
    const edit = this.history?.present
    if (!edit) return
    if (input.value.trim() === '' || !Number.isFinite(value)) {
      input.value = String(edit.crop[key])
      return
    }
    const next = setCrop(edit, { [key]: value })
    this.commit(next)
    this.announceCrop(next)
    // The crop may keep a value the field doesn't show yet: a ratio or the image's edge stops it.
    input.value = String(next.crop[key])
  }

  // ----- Filters -------------------------------------------------------------------------

  previewFilter = (filter: ImageFilter, [value]: number[]): void => {
    const edit = this.history?.present
    if (edit) this.draft = setImageFilter(edit, filter, value ?? 0)
  }

  commitFilter = (filter: ImageFilter, [value]: number[]): void => {
    this.#change(edit => setImageFilter(edit, filter, value ?? 0), filter)
  }

  // ----- Marks ---------------------------------------------------------------------------

  #newMark(kind: 'arrow' | 'text', [x, y]: EditPoint, edit: ImageEdit): NewImageMark {
    const sizes = markSizes(edit)
    if (kind === 'arrow') {
      const half = sizes.arrow / 2
      return { kind, from: [x - half, y], to: [x + half, y], color: this.color, width: sizes.line }
    }
    return {
      kind,
      at: [x, y],
      text: translate(this, messages.imageEditorNewText),
      color: this.color,
      size: sizes.text,
    }
  }

  /** Adds a mark at `point`, kept inside the image, selects it and says so. */
  #add(kind: 'arrow' | 'text', point?: EditPoint): void {
    const edit = this.history?.present
    if (!edit) return
    const { width, height } = orientedSize(edit)
    const at: EditPoint = point ?? [Math.round(width / 2), Math.round(height / 2)]
    const id = edit.nextId
    let next = addMark(edit, this.#newMark(kind, at, edit))
    // A mark that hangs over the edge moves in, where it fits.
    next = moveMark(next, id, 0, 0)
    this.commit(next)
    this.selectedId = id
    if (this.tool === 'crop') this.tool = kind
    this.#announceMark(messages.imageEditorMarkAdded, id)
    if (kind === 'text') this.#focusTextField()
  }

  addArrow = (): void => this.#add('arrow')
  addText = (): void => this.#add('text')

  #nameOf(id: number): string {
    return this.marks.find(entry => entry.mark.id === id)?.name ?? ''
  }

  #announceMark(message: Message, id: number, name = this.#nameOf(id)): void {
    this.announce(message, { mark: name })
  }

  #focusTextField(): void {
    afterImageEditRender(() => {
      const field = document.getElementById(this.ids.markText) as HTMLInputElement | null
      field?.focus()
      field?.select()
    })
  }

  selectMark = (id: number): void => {
    this.selectedId = id
    const mark = markOf(this.edit!, id)
    if (mark && this.tool === 'crop') this.tool = mark.kind
  }

  deleteMark = (id: number): void => {
    const name = this.#nameOf(id)
    if (this.#change(edit => removeMark(edit, id))) {
      if (this.selectedId === id) this.selectedId = undefined
      this.#announceMark(messages.imageEditorMarkDeleted, id, name)
    }
  }

  setMarkField = (key: 'x' | 'y', event: Event): void => {
    const input = event.currentTarget as HTMLInputElement
    const id = this.selectedId
    const edit = this.history?.present
    const mark = markOf(edit!, id)
    if (!edit || id === undefined || !mark) return
    const box = markBounds(mark)
    const value = Number(input.value)
    if (input.value.trim() === '' || !Number.isFinite(value)) {
      input.value = String(box[key])
      return
    }
    const next = placeMark(edit, id, key === 'x' ? value : box.x, key === 'y' ? value : box.y)
    this.commit(next)
    this.#announceMoved(next, id)
    input.value = String(markBounds(markOf(next, id)!)[key])
  }

  setMarkText = (event: Event): void => {
    const id = this.selectedId
    if (id === undefined) return
    const text = (event.currentTarget as HTMLInputElement).value
    this.#change(edit => updateMark(edit, id, { text }), `text-${id}`)
  }

  #announceMoved(edit: ImageEdit, id: number): void {
    const mark = markOf(edit, id)
    if (!mark) return
    const box = markBounds(mark)
    this.announce(messages.imageEditorMarkMoved, { mark: this.#nameOf(id), x: box.x, y: box.y })
  }

  get selectedX(): number {
    return this.selected ? markBounds(this.selected.mark).x : 0
  }

  get selectedY(): number {
    return this.selected ? markBounds(this.selected.mark).y : 0
  }

  // ----- Keys ----------------------------------------------------------------------------

  /** Arrow keys on a crop handle move it; on the crop box, they move the box. */
  handleKeydown = (handle: CropHandle, event: KeyboardEvent): void => {
    const delta = arrowDelta(event)
    if (!delta || event.altKey || event.ctrlKey || event.metaKey) return
    // The view pans with the arrows too: the handle takes them first.
    event.preventDefault()
    event.stopPropagation()
    const next = this.#change(
      edit => resizeCrop(edit, handle, delta[0], delta[1]),
      `crop-${handle}`,
    )
    if (next) this.announceCrop(next)
  }

  /** Arrow keys on the selected mark move it; Delete and Backspace remove it. */
  markKeydown = (event: KeyboardEvent): void => {
    const id = this.selectedId
    if (id === undefined || event.altKey || event.ctrlKey || event.metaKey) return
    if (event.key === 'Delete' || event.key === 'Backspace') {
      event.preventDefault()
      event.stopPropagation()
      this.deleteMark(id)
      return
    }
    const delta = arrowDelta(event)
    if (!delta) return
    event.preventDefault()
    event.stopPropagation()
    const next = this.#change(edit => moveMark(edit, id, delta[0], delta[1]), `mark-${id}`)
    if (next) this.#announceMoved(next, id)
  }

  /** Ctrl+Z undoes, and Ctrl+Shift+Z or Ctrl+Y redoes, outside a text field. */
  keydown = (event: KeyboardEvent): void => {
    if (!(event.ctrlKey || event.metaKey) || event.altKey) return
    const target = event.target
    if (target instanceof HTMLTextAreaElement) return
    if (target instanceof HTMLInputElement && target.type !== 'range') return
    const key = event.key.toLowerCase()
    if (key === 'z' && !event.shiftKey) this.undo()
    else if ((key === 'z' && event.shiftKey) || key === 'y') this.redo()
    else return
    event.preventDefault()
  }

  // ----- The pointer on the image --------------------------------------------------------

  registerStage = (element: HTMLElement | null): void => {
    this.stage = element
  }

  /** Where a pointer is on the oriented image, in its pixels, kept inside it. */
  #pointOf(event: PointerEvent): EditPoint {
    const box = this.stage?.getBoundingClientRect()
    const { width, height } = this.size
    if (!box || !box.width || !box.height) return [0, 0]
    const x = ((event.clientX - box.left) / box.width) * width
    const y = ((event.clientY - box.top) / box.height) * height
    return [
      Math.round(Math.min(Math.max(x, 0), width)),
      Math.round(Math.min(Math.max(y, 0), height)),
    ]
  }

  /** How many pixels of the image one CSS pixel on screen is. */
  get #scale(): number {
    const box = this.stage?.getBoundingClientRect()
    return box?.width ? this.size.width / box.width : 1
  }

  pointerDown = (event: PointerEvent): void => {
    const edit = this.history?.present
    if (!edit || this.#press || (event.pointerType === 'mouse' && event.button !== 0)) return
    const target = event.target as Element
    const point = this.#pointOf(event)
    const handle = target.closest('[data-handle]')?.getAttribute('data-handle') as
      CropHandle | null | undefined
    const onMarkBox = target.closest('[data-mark-box]') !== null
    let kind: Press['kind']
    let id: number | undefined
    if (this.isCropping) {
      // Off the crop box, the press pans the view.
      if (!handle) return
      kind = 'crop'
    } else if (onMarkBox && this.selectedId !== undefined) {
      kind = 'mark'
      id = this.selectedId
    } else if (this.tool === 'draw') {
      kind = 'draw'
    } else {
      const hit = markAt(edit, point, HIT_SLOP * this.#scale)
      if (hit) {
        this.selectedId = hit.id
        kind = 'mark'
        id = hit.id
      } else {
        kind = this.tool as 'arrow' | 'text'
      }
    }
    // The press is the editor's: the view must not pan.
    event.stopPropagation()
    try {
      ;(event.currentTarget as HTMLElement).setPointerCapture(event.pointerId)
    } catch {
      // A pointer the browser does not know (a synthetic event) can't be captured.
    }
    this.#press = {
      kind,
      handle: handle ?? undefined,
      id,
      start: edit,
      from: point,
      clientX: event.clientX,
      clientY: event.clientY,
      pointerId: event.pointerId,
      moved: false,
    }
  }

  pointerMove = (event: PointerEvent): void => {
    const press = this.#press
    if (!press || press.pointerId !== event.pointerId) return
    if (
      !press.moved &&
      Math.hypot(event.clientX - press.clientX, event.clientY - press.clientY) <= DRAG_THRESHOLD
    ) {
      return
    }
    press.moved = true
    const point = this.#pointOf(event)
    const dx = point[0] - press.from[0]
    const dy = point[1] - press.from[1]
    const start = press.start
    const sizes = markSizes(start)
    switch (press.kind) {
      case 'crop':
        this.draft = resizeCrop(start, press.handle!, dx, dy)
        break
      case 'mark':
        this.draft = moveMark(start, press.id!, dx, dy)
        break
      case 'draw': {
        const id = start.nextId
        const current = this.draft ? markOf(this.draft, id) : undefined
        this.draft =
          current?.kind === 'draw'
            ? updateMark(this.draft!, id, { points: [...current.points, point] })
            : addMark(start, {
                kind: 'draw',
                points: [press.from, point],
                color: this.color,
                width: sizes.line,
              })
        this.selectedId = id
        break
      }
      case 'arrow':
        this.draft = addMark(start, {
          kind: 'arrow',
          from: press.from,
          to: point,
          color: this.color,
          width: sizes.line,
        })
        this.selectedId = start.nextId
        break
      case 'text':
        break
    }
  }

  pointerUp = (event: PointerEvent): void => {
    const press = this.#press
    if (!press || press.pointerId !== event.pointerId) return
    this.#press = undefined
    if (press.moved) {
      const draft = this.draft
      if (draft) {
        this.commit(draft)
        if (press.kind === 'crop') this.announceCrop(draft)
        else if (press.kind === 'mark') this.#announceMoved(draft, press.id!)
        else if (press.kind !== 'text') {
          this.#announceMark(messages.imageEditorMarkAdded, press.start.nextId)
        }
        return
      }
    }
    // A click, with no drag: the single-pointer way to add a mark.
    this.draft = undefined
    if (press.kind === 'draw') this.#clickDraw(press.from)
    else if (press.kind === 'arrow' || press.kind === 'text') this.#add(press.kind, press.from)
  }

  pointerCancel = (event: PointerEvent): void => {
    if (this.#press?.pointerId !== event.pointerId) return
    this.#press = undefined
    this.draft = undefined
  }

  /**
   * A click with the draw tool: the first starts a line at the point; each next one adds a
   * point to the selected line. So a line is drawn with clicks, no drag.
   */
  #clickDraw(point: EditPoint): void {
    const edit = this.history?.present
    if (!edit) return
    const selected = markOf(edit, this.selectedId)
    if (selected?.kind === 'draw') {
      this.commit(updateMark(edit, selected.id, { points: [...selected.points, point] }))
      return
    }
    const id = edit.nextId
    this.commit(
      addMark(edit, {
        kind: 'draw',
        points: [point],
        color: this.color,
        width: markSizes(edit).line,
      }),
    )
    this.selectedId = id
    this.#announceMark(messages.imageEditorMarkAdded, id)
  }

  <template>
    <div
      id={{this.id}}
      class="jn-image-editor"
      role="region"
      aria-label={{this.label}}
      data-slot="image-editor"
      data-state={{this.status}}
      data-tool={{this.tool}}
      data-test-jn="image-editor"
      data-test-jn-name={{@name}}
      ...attributes
      {{afterRenderOf (fn this.load @src) @src}}
      {{on "keydown" this.keydown}}
    >
      {{#if this.isReady}}
        <Toolbar
          class="jn-image-editor-toolbar"
          aria-label={{t messages.imageEditorToolbar}}
          data-test-jn-part="toolbar"
          data-test-jn-owner={{this.id}}
          as |bar|
        >
          <bar.Group aria-label={{t messages.imageEditorTools}}>
            {{#each this.tools as |tool|}}
              <Toggle
                {{bar.item}}
                @size="sm"
                @pressed={{tool.pressed}}
                @onPressedChange={{fn this.chooseTool tool.tool}}
                aria-label={{tool.label}}
                data-test-jn-part="tool"
                data-test-jn-value={{tool.tool}}
                data-test-jn-owner={{this.id}}
              ><Icon @icon={{tool.icon}} /></Toggle>
            {{/each}}
          </bar.Group>
          <bar.Separator />
          <bar.Group aria-label={{t messages.imageEditorTransform}}>
            <ActionButton
              @item={{bar.item}}
              @owner={{this.id}}
              @part="rotate-left"
              @icon={{RotateCcw}}
              @label={{t messages.imageEditorRotateLeft}}
              @action={{this.rotateLeft}}
            />
            <ActionButton
              @item={{bar.item}}
              @owner={{this.id}}
              @part="rotate-right"
              @icon={{RotateCw}}
              @label={{t messages.imageEditorRotateRight}}
              @action={{this.rotateRight}}
            />
            <ActionButton
              @item={{bar.item}}
              @owner={{this.id}}
              @part="flip-horizontal"
              @icon={{FlipHorizontal2}}
              @label={{t messages.imageEditorFlipHorizontal}}
              @action={{this.flipHorizontal}}
            />
            <ActionButton
              @item={{bar.item}}
              @owner={{this.id}}
              @part="flip-vertical"
              @icon={{FlipVertical2}}
              @label={{t messages.imageEditorFlipVertical}}
              @action={{this.flipVertical}}
            />
          </bar.Group>
          <bar.Separator />
          <bar.Group aria-label={{t messages.imageEditorHistory}}>
            <ActionButton
              @item={{bar.item}}
              @owner={{this.id}}
              @part="undo"
              @icon={{Undo2}}
              @label={{t messages.imageEditorUndo}}
              @action={{this.undo}}
              @disabled={{if this.canUndo false true}}
            />
            <ActionButton
              @item={{bar.item}}
              @owner={{this.id}}
              @part="redo"
              @icon={{Redo2}}
              @label={{t messages.imageEditorRedo}}
              @action={{this.redo}}
              @disabled={{if this.canRedo false true}}
            />
            <ActionButton
              @item={{bar.item}}
              @owner={{this.id}}
              @part="reset"
              @icon={{ListRestart}}
              @label={{t messages.imageEditorReset}}
              @action={{this.reset}}
              @disabled={{if this.canReset false true}}
            />
          </bar.Group>
          <bar.Spacer />
          <Button
            {{bar.item}}
            @size="sm"
            type="button"
            aria-disabled={{if this.saving "true"}}
            data-test-jn-part="save"
            data-test-jn-owner={{this.id}}
            {{on "click" this.save}}
          >
            <Icon @icon={{Save}} data-icon="inline-start" />
            {{t messages.imageEditorSave}}
          </Button>
        </Toolbar>

        <div class="jn-image-editor-body" data-slot="image-editor-body">
          <PanZoom
            class="jn-image-editor-view"
            @label={{t messages.imageEditorView}}
            @minZoom={{0.05}}
            data-test-jn-part="view"
            data-test-jn-owner={{this.id}}
            as |pz|
          >
            <pz.Content>
              <div
                class="jn-image-editor-stage"
                data-slot="image-editor-stage"
                data-test-jn-part="stage"
                data-test-jn-owner={{this.id}}
                data-width={{this.size.width}}
                data-height={{this.size.height}}
                {{elementRef this.registerStage}}
                {{sizeImageStage this.size.width this.size.height pz.state.zoom}}
                {{afterRenderOf pz.fit this.fitKey}}
                {{on "pointerdown" this.pointerDown}}
                {{on "pointermove" this.pointerMove}}
                {{on "pointerup" this.pointerUp}}
                {{on "pointercancel" this.pointerCancel}}
              >
                <canvas
                  class="jn-image-editor-canvas"
                  data-slot="image-editor-canvas"
                  data-test-jn-part="canvas"
                  data-test-jn-owner={{this.id}}
                  role="img"
                  aria-label={{this.alt}}
                  aria-describedby={{unless this.isCropping this.ids.stageHelp}}
                  {{paintImageEdit this.image this.edit}}
                ></canvas>
                <div class="jn-image-editor-shade" data-slot="image-editor-shade">
                  <div
                    class="jn-image-editor-shade-hole"
                    {{placeRect this.crop this.size.width this.size.height}}
                  ></div>
                </div>
                <div
                  class="jn-image-editor-crop"
                  data-slot="image-editor-crop"
                  data-test-jn-part="crop-box"
                  data-test-jn-owner={{this.id}}
                  data-active={{if this.isCropping ""}}
                  {{placeRect this.crop this.size.width this.size.height}}
                >
                  {{#if this.isCropping}}
                    <button
                      type="button"
                      class="jn-image-editor-crop-move"
                      data-slot="image-editor-crop-move"
                      data-handle="move"
                      data-test-jn-part="handle"
                      data-test-jn-value="move"
                      data-test-jn-owner={{this.id}}
                      aria-label={{t messages.imageEditorMoveCrop}}
                      aria-describedby={{this.ids.handleHelp}}
                      {{on "keydown" (fn this.handleKeydown "move")}}
                    ></button>
                    {{#each this.handles as |h|}}
                      <button
                        type="button"
                        class="jn-image-editor-handle"
                        data-slot="image-editor-handle"
                        data-handle={{h.handle}}
                        data-test-jn-part="handle"
                        data-test-jn-value={{h.handle}}
                        data-test-jn-owner={{this.id}}
                        aria-label={{h.label}}
                        aria-describedby={{this.ids.handleHelp}}
                        {{on "keydown" (fn this.handleKeydown h.handle)}}
                      ></button>
                    {{/each}}
                  {{/if}}
                </div>
                {{#if this.showMarkBox}}
                  {{#let this.selected as |selected|}}
                    {{#if selected}}
                      <button
                        type="button"
                        class="jn-image-editor-mark-box"
                        data-slot="image-editor-mark-box"
                        data-mark-box=""
                        data-test-jn-part="mark-box"
                        data-test-jn-owner={{this.id}}
                        aria-label={{this.moveMarkLabel}}
                        aria-describedby={{this.ids.markHelp}}
                        {{placeRect selected.box this.size.width this.size.height}}
                        {{on "keydown" this.markKeydown}}
                      ></button>
                    {{/if}}
                  {{/let}}
                {{/if}}
              </div>
            </pz.Content>
            <pz.Toolbar />
          </PanZoom>

          <div class="jn-image-editor-panel" data-slot="image-editor-panel">
            <fieldset class="jn-image-editor-fieldset" data-test-jn-part="crop">
              <legend class="jn-image-editor-legend">{{t messages.imageEditorCrop}}</legend>
              <div class="jn-image-editor-field jn-image-editor-field-wide">
                <label for={{this.ids.ratio}} {{asLabel}}>{{t messages.imageEditorRatio}}</label>
                <NativeSelect
                  id={{this.ids.ratio}}
                  @size="sm"
                  @value={{this.ratio}}
                  @onValueChange={{this.setRatio}}
                  data-test-jn-part="ratio"
                  data-test-jn-owner={{this.id}}
                  as |s|
                >
                  {{#each this.ratios as |ratio|}}
                    <s.Option @value={{ratio.value}}>{{ratio.label}}</s.Option>
                  {{/each}}
                </NativeSelect>
              </div>
              <NumberField
                @id={{this.ids.x}}
                @label={{t messages.imageEditorX}}
                @part="crop-x"
                @value={{this.crop.x}}
                @onChange={{fn this.setCropField "x"}}
              />
              <NumberField
                @id={{this.ids.y}}
                @label={{t messages.imageEditorY}}
                @part="crop-y"
                @value={{this.crop.y}}
                @onChange={{fn this.setCropField "y"}}
              />
              <NumberField
                @id={{this.ids.width}}
                @label={{t messages.imageEditorWidth}}
                @part="crop-width"
                @value={{this.crop.width}}
                @min={{1}}
                @onChange={{fn this.setCropField "width"}}
              />
              <NumberField
                @id={{this.ids.height}}
                @label={{t messages.imageEditorHeight}}
                @part="crop-height"
                @value={{this.crop.height}}
                @min={{1}}
                @onChange={{fn this.setCropField "height"}}
              />
            </fieldset>

            <fieldset class="jn-image-editor-fieldset" data-test-jn-part="adjust">
              <legend class="jn-image-editor-legend">{{t messages.imageEditorAdjust}}</legend>
              <div class="jn-image-editor-field jn-image-editor-field-wide">
                <span aria-hidden="true" {{asLabel}}>{{t messages.imageEditorBrightness}}</span>
                <Slider
                  @name="brightness"
                  @value={{array this.brightness}}
                  @min={{-100}}
                  @max={{100}}
                  @onValueChange={{fn this.previewFilter "brightness"}}
                  @onValueCommit={{fn this.commitFilter "brightness"}}
                  @getThumbLabel={{this.brightnessLabel}}
                />
              </div>
              <div class="jn-image-editor-field jn-image-editor-field-wide">
                <span aria-hidden="true" {{asLabel}}>{{t messages.imageEditorContrast}}</span>
                <Slider
                  @name="contrast"
                  @value={{array this.contrast}}
                  @min={{-100}}
                  @max={{100}}
                  @onValueChange={{fn this.previewFilter "contrast"}}
                  @onValueCommit={{fn this.commitFilter "contrast"}}
                  @getThumbLabel={{this.contrastLabel}}
                />
              </div>
            </fieldset>

            <fieldset class="jn-image-editor-fieldset" data-test-jn-part="marks">
              <legend class="jn-image-editor-legend">{{t messages.imageEditorMarks}}</legend>
              <div class="jn-image-editor-actions">
                <Button
                  @variant="outline"
                  @size="sm"
                  type="button"
                  data-test-jn-part="add-arrow"
                  data-test-jn-owner={{this.id}}
                  {{on "click" this.addArrow}}
                ><Icon @icon={{MoveUpRight}} data-icon="inline-start" />{{t
                    messages.imageEditorAddArrow
                  }}</Button>
                <Button
                  @variant="outline"
                  @size="sm"
                  type="button"
                  data-test-jn-part="add-text"
                  data-test-jn-owner={{this.id}}
                  {{on "click" this.addText}}
                ><Icon @icon={{Type}} data-icon="inline-start" />{{t
                    messages.imageEditorAddText
                  }}</Button>
              </div>
              {{#if this.marks.length}}
                <ul class="jn-image-editor-marks" data-slot="image-editor-marks">
                  {{#each this.marks as |item|}}
                    <li class="jn-image-editor-mark" data-slot="image-editor-mark">
                      <Button
                        @variant={{if item.selected "secondary" "ghost"}}
                        @size="sm"
                        type="button"
                        class="jn-image-editor-mark-name"
                        aria-pressed={{if item.selected "true" "false"}}
                        data-test-jn-part="mark"
                        data-test-jn-value={{item.mark.id}}
                        data-test-jn-owner={{this.id}}
                        {{on "click" (fn this.selectMark item.mark.id)}}
                      >{{item.name}}</Button>
                      <Button
                        @variant="ghost"
                        @size="icon-sm"
                        type="button"
                        aria-label={{item.deleteLabel}}
                        data-test-jn-part="delete-mark"
                        data-test-jn-value={{item.mark.id}}
                        data-test-jn-owner={{this.id}}
                        {{on "click" (fn this.deleteMark item.mark.id)}}
                      ><Icon @icon={{Trash2}} /></Button>
                    </li>
                  {{/each}}
                </ul>
              {{else}}
                <p class="jn-image-editor-empty">{{t messages.imageEditorNoMarks}}</p>
              {{/if}}
              {{#if this.selected}}
                <div class="jn-image-editor-mark-fields" data-slot="image-editor-mark-fields">
                  <NumberField
                    @id={{this.ids.markX}}
                    @label={{t messages.imageEditorX}}
                    @part="mark-x"
                    @value={{this.selectedX}}
                    @onChange={{fn this.setMarkField "x"}}
                  />
                  <NumberField
                    @id={{this.ids.markY}}
                    @label={{t messages.imageEditorY}}
                    @part="mark-y"
                    @value={{this.selectedY}}
                    @onChange={{fn this.setMarkField "y"}}
                  />
                  {{#if this.isTextSelected}}
                    <div class="jn-image-editor-field jn-image-editor-field-wide">
                      <label for={{this.ids.markText}} {{asLabel}}>{{t
                          messages.imageEditorMarkTextValue
                        }}</label>
                      <input
                        id={{this.ids.markText}}
                        type="text"
                        value={{this.selectedText}}
                        data-test-jn-part="mark-text"
                        {{asInput}}
                        {{on "input" this.setMarkText}}
                      />
                    </div>
                  {{/if}}
                </div>
              {{/if}}
            </fieldset>
          </div>
        </div>
        <span id={{this.ids.handleHelp}} hidden>{{t messages.imageEditorMoveInstructions}}</span>
        <span id={{this.ids.markHelp}} hidden>{{t messages.imageEditorMarkInstructions}}</span>
        <span id={{this.ids.stageHelp}} hidden>{{t messages.imageEditorStageInstructions}}</span>
      {{else if this.isError}}
        <Alert
          @variant="destructive"
          class="jn-image-editor-alert"
          data-test-jn-part="error"
          as |a|
        >
          <a.Title>{{t messages.imageEditorLoadError}}</a.Title>
        </Alert>
      {{else}}
        <p class="jn-image-editor-loading" data-test-jn-part="loading">
          <Spinner @label={{t messages.imageEditorLoading}} />
          <span aria-hidden="true">{{t messages.imageEditorLoading}}</span>
        </p>
      {{/if}}
      <p
        class="jn-image-editor-status"
        role="status"
        data-test-jn-part="status"
        {{visuallyHidden}}
      >{{this.announcement}}</p>
    </div>
  </template>
}

interface ActionButtonSignature {
  Args: {
    item: Toolbar['roving']['item']
    owner: string
    part: string
    icon: IconNode
    label: string
    action: () => void
    disabled?: boolean
  }
  Element: HTMLButtonElement | HTMLAnchorElement
}

/**
 * One of the toolbar's buttons. A button that can't act now is `aria-disabled`, not
 * `disabled`, so it keeps its place in the toolbar's arrow-key order and keeps focus.
 */
const ActionButton: TOC<ActionButtonSignature> = <template>
  <Button
    {{@item}}
    @variant="ghost"
    @size="icon-sm"
    type="button"
    aria-label={{@label}}
    aria-disabled={{if @disabled "true"}}
    data-test-jn-part={{@part}}
    data-test-jn-owner={{@owner}}
    {{on "click" @action}}
  ><Icon @icon={{@icon}} /></Button>
</template>

interface NumberFieldSignature {
  Args: {
    id: string
    label: string
    part: string
    value: number
    min?: number
    onChange: (event: Event) => void
  }
}

/** A labelled number field, which changes the edit when the user commits a value. */
const NumberField: TOC<NumberFieldSignature> = <template>
  <div class="jn-image-editor-field">
    <label for={{@id}} {{asLabel}}>{{@label}}</label>
    <input
      id={{@id}}
      type="number"
      inputmode="numeric"
      step="1"
      min={{if @min @min 0}}
      value={{@value}}
      data-test-jn-part={{@part}}
      {{asInput}}
      {{on "change" @onChange}}
    />
  </div>
</template>

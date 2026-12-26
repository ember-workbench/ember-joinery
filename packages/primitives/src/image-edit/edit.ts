/**
 * The edits of an image as plain data: where it is cropped, how it is turned and flipped, the
 * marks drawn on it, and its brightness and contrast. Each function returns a new edit, so an
 * undo history is a list of them.
 *
 * Every position is in pixels of the oriented image: the source image after its rotation and
 * flip, before the crop. A rotation or a flip moves the crop and the marks with the image.
 */

/** A crop's aspect ratio: `free`, or a fixed width to height. */
export type CropRatio = 'free' | '1:1' | '4:3' | '16:9'

/** Every crop ratio, in the order an editor offers them. */
export const CROP_RATIOS: readonly CropRatio[] = Object.freeze(['free', '1:1', '4:3', '16:9'])

/** A quarter turn, clockwise, in degrees. */
export type EditRotation = 0 | 90 | 180 | 270

/** A rectangle of the oriented image, in pixels. */
export interface CropRect {
  x: number
  y: number
  width: number
  height: number
}

/** A point of the oriented image, in pixels: `[x, y]`. */
export type EditPoint = [number, number]

/** A side or a corner of the crop box that a drag or a key moves, or `move` for the box. */
export type CropHandle = 'n' | 'ne' | 'e' | 'se' | 's' | 'sw' | 'w' | 'nw' | 'move'

/** The crop box's handles, clockwise from the top left corner. */
export const CROP_HANDLES: readonly CropHandle[] = Object.freeze([
  'nw',
  'n',
  'ne',
  'e',
  'se',
  's',
  'sw',
  'w',
])

/** A freehand line. */
export interface DrawMark {
  id: number
  kind: 'draw'
  points: EditPoint[]
  color: string
  /** The line's width, in pixels. */
  width: number
}

/** An arrow, from its tail to its head. */
export interface ArrowMark {
  id: number
  kind: 'arrow'
  from: EditPoint
  to: EditPoint
  color: string
  width: number
}

/** A line of text, centred on `at`. */
export interface TextMark {
  id: number
  kind: 'text'
  at: EditPoint
  text: string
  color: string
  /** The font size, in pixels. */
  size: number
}

/** A mark drawn on the image. */
export type ImageMark = DrawMark | ArrowMark | TextMark

/** The kinds of mark. */
export type ImageMarkKind = ImageMark['kind']

/** A mark before it has an id: what `addMark()` takes. */
export type NewImageMark = Omit<DrawMark, 'id'> | Omit<ArrowMark, 'id'> | Omit<TextMark, 'id'>

/** Every edit of one image. */
export interface ImageEdit {
  /** The source image's width, in pixels. */
  width: number
  /** The source image's height, in pixels. */
  height: number
  /** The quarter turns, clockwise. */
  rotation: EditRotation
  /** Whether the source is mirrored left to right before it turns. */
  flipped: boolean
  /** The part of the oriented image to keep. */
  crop: CropRect
  /** The crop's aspect ratio. */
  ratio: CropRatio
  /** The marks, in the order they were added: later ones draw on top. */
  marks: ImageMark[]
  /** From -100 (black) to 100 (twice as bright). 0 changes nothing. */
  brightness: number
  /** From -100 (flat grey) to 100 (twice the contrast). 0 changes nothing. */
  contrast: number
  /** The id the next mark gets. */
  nextId: number
}

/** The smallest side a crop can have, in pixels. */
export const MIN_CROP_SIZE = 8

/** A filter's limits. */
export const FILTER_MIN = -100
export const FILTER_MAX = 100

function clampTo(value: number, min: number, max: number): number {
  return Math.min(Math.max(value, min), max)
}

function round(value: number): number {
  return Math.round(value)
}

/** No edits on an image of `width` × `height` pixels: the crop is the whole image. */
export function createImageEdit(width: number, height: number): ImageEdit {
  const w = Math.max(1, round(width))
  const h = Math.max(1, round(height))
  return {
    width: w,
    height: h,
    rotation: 0,
    flipped: false,
    crop: { x: 0, y: 0, width: w, height: h },
    ratio: 'free',
    marks: [],
    brightness: 0,
    contrast: 0,
    nextId: 1,
  }
}

/** The oriented image's size: the source's, with the sides swapped by a quarter turn. */
export function orientedSize(edit: ImageEdit): { width: number; height: number } {
  return edit.rotation === 90 || edit.rotation === 270
    ? { width: edit.height, height: edit.width }
    : { width: edit.width, height: edit.height }
}

/** The ratio's width divided by its height, or `undefined` for `free`. */
export function ratioValue(ratio: CropRatio): number | undefined {
  switch (ratio) {
    case '1:1':
      return 1
    case '4:3':
      return 4 / 3
    case '16:9':
      return 16 / 9
    default:
      return undefined
  }
}

// ----- Turning and flipping ------------------------------------------------------------

type PointMap = (point: EditPoint) => EditPoint
type RectMap = (rect: CropRect) => CropRect

function mapMark(mark: ImageMark, map: PointMap): ImageMark {
  switch (mark.kind) {
    case 'draw':
      return { ...mark, points: mark.points.map(map) }
    case 'arrow':
      return { ...mark, from: map(mark.from), to: map(mark.to) }
    case 'text':
      return { ...mark, at: map(mark.at) }
  }
}

function remap(edit: ImageEdit, point: PointMap, rect: RectMap): Pick<ImageEdit, 'crop' | 'marks'> {
  return { crop: rect(edit.crop), marks: edit.marks.map(mark => mapMark(mark, point)) }
}

function turn(rotation: number, by: number): EditRotation {
  return ((((rotation + by) % 360) + 360) % 360) as EditRotation
}

/** The image turned a quarter turn `left` (anticlockwise) or `right` (clockwise). */
export function rotateImage(edit: ImageEdit, direction: 'left' | 'right'): ImageEdit {
  const { width: W, height: H } = orientedSize(edit)
  const moved =
    direction === 'right'
      ? remap(
          edit,
          ([x, y]) => [H - y, x],
          r => ({ x: H - r.y - r.height, y: r.x, width: r.height, height: r.width }),
        )
      : remap(
          edit,
          ([x, y]) => [y, W - x],
          r => ({ x: r.y, y: W - r.x - r.width, width: r.height, height: r.width }),
        )
  return { ...edit, ...moved, rotation: turn(edit.rotation, direction === 'right' ? 90 : -90) }
}

/** The image mirrored `horizontal`ly (left to right) or `vertical`ly (top to bottom). */
export function flipImage(edit: ImageEdit, axis: 'horizontal' | 'vertical'): ImageEdit {
  const { width: W, height: H } = orientedSize(edit)
  if (axis === 'horizontal') {
    return {
      ...edit,
      ...remap(
        edit,
        ([x, y]) => [W - x, y],
        r => ({ ...r, x: W - r.x - r.width }),
      ),
      // A mirror after a turn is the mirror before it, turned the other way.
      rotation: turn(0, -edit.rotation),
      flipped: !edit.flipped,
    }
  }
  return {
    ...edit,
    ...remap(
      edit,
      ([x, y]) => [x, H - y],
      r => ({ ...r, y: H - r.y - r.height }),
    ),
    rotation: turn(180, -edit.rotation),
    flipped: !edit.flipped,
  }
}

// ----- The crop ------------------------------------------------------------------------

/**
 * `rect` kept inside the oriented image, and at least `MIN_CROP_SIZE` on each side. With a
 * fixed `ratio`, its height follows its width; a rect too big for the image shrinks, and keeps
 * the ratio.
 */
export function fitCrop(edit: ImageEdit, rect: CropRect, ratio = edit.ratio): CropRect {
  const { width: W, height: H } = orientedSize(edit)
  const r = ratioValue(ratio)
  let width = clampTo(rect.width, Math.min(MIN_CROP_SIZE, W), W)
  let height = clampTo(rect.height, Math.min(MIN_CROP_SIZE, H), H)
  if (r) {
    height = width / r
    if (height > H) {
      height = H
      width = H * r
    }
    if (width > W) {
      width = W
      height = W / r
    }
  }
  width = round(width)
  height = round(height)
  return {
    x: round(clampTo(rect.x, 0, W - width)),
    y: round(clampTo(rect.y, 0, H - height)),
    width,
    height,
  }
}

/** The edit with a new aspect ratio: the crop becomes the largest box of it, centred on the old one. */
export function setCropRatio(edit: ImageEdit, ratio: CropRatio): ImageEdit {
  const r = ratioValue(ratio)
  if (!r) return { ...edit, ratio }
  const { crop } = edit
  let width = crop.width
  let height = width / r
  if (height > crop.height) {
    height = crop.height
    width = height * r
  }
  const centred = {
    x: crop.x + (crop.width - width) / 2,
    y: crop.y + (crop.height - height) / 2,
    width,
    height,
  }
  return { ...edit, ratio, crop: fitCrop(edit, centred, ratio) }
}

/**
 * The edit with some of the crop's values changed, as number fields change them. With a fixed
 * ratio, a new width sets the height, and a new height sets the width.
 */
export function setCrop(edit: ImageEdit, changes: Partial<CropRect>): ImageEdit {
  const r = ratioValue(edit.ratio)
  const next = { ...edit.crop, ...changes }
  if (r && changes.height !== undefined && changes.width === undefined) {
    next.width = next.height * r
    const fitted = fitCrop(edit, next)
    // Fit by height: fitCrop() lets the width lead.
    return { ...edit, crop: fitted }
  }
  return { ...edit, crop: fitCrop(edit, next) }
}

/**
 * The crop as a drag or a key leaves it: `handle` moved by (`dx`, `dy`) pixels from where it
 * is in `edit`. `move` moves the box; a side moves one edge; a corner moves two. With a fixed
 * ratio, the corner across from the handle stays put, or, for a side, the middle of the other
 * axis.
 */
export function resizeCrop(edit: ImageEdit, handle: CropHandle, dx: number, dy: number): ImageEdit {
  const { width: W, height: H } = orientedSize(edit)
  const c = edit.crop
  if (handle === 'move') {
    return {
      ...edit,
      crop: {
        ...c,
        x: round(clampTo(c.x + dx, 0, W - c.width)),
        y: round(clampTo(c.y + dy, 0, H - c.height)),
      },
    }
  }
  const min = MIN_CROP_SIZE
  let left = c.x
  let top = c.y
  let right = c.x + c.width
  let bottom = c.y + c.height
  if (handle.includes('w')) left = clampTo(left + dx, 0, right - min)
  if (handle.includes('e')) right = clampTo(right + dx, left + min, W)
  if (handle.includes('n')) top = clampTo(top + dy, 0, bottom - min)
  if (handle.includes('s')) bottom = clampTo(bottom + dy, top + min, H)
  const r = ratioValue(edit.ratio)
  if (!r) {
    return {
      ...edit,
      crop: {
        x: round(left),
        y: round(top),
        width: round(right - left),
        height: round(bottom - top),
      },
    }
  }
  return { ...edit, crop: keepRatio(handle, { left, top, right, bottom }, c, { r, W, H }) }
}

interface Edges {
  left: number
  top: number
  right: number
  bottom: number
}

/** The part of the box that a handle moves on an axis: an edge, or none (the middle stays). */
type Side = 'start' | 'end' | 'none'

function sideOf(handle: CropHandle, start: 'w' | 'n', end: 'e' | 's'): Side {
  if (handle.includes(start)) return 'start'
  return handle.includes(end) ? 'end' : 'none'
}

/** One axis of a fixed-ratio resize. */
interface Axis {
  side: Side
  /** Where the box is anchored: the opposite edge, or the middle where the handle has no edge. */
  anchor: number
  /** The length of the image. */
  limit: number
}

function axisOf(side: Side, [start, end]: [number, number], middle: number, limit: number): Axis {
  if (side === 'none') return { side, anchor: middle, limit }
  return { side, anchor: side === 'start' ? end : start, limit }
}

/** The room the image leaves on the side the box grows to. */
function roomOf({ side, anchor, limit }: Axis): number {
  if (side === 'start') return anchor
  return side === 'end' ? limit - anchor : 2 * Math.min(anchor, limit - anchor)
}

/** Where a box of this length starts on the axis, kept in the image. */
function startOf({ side, anchor, limit }: Axis, length: number): number {
  let start = anchor
  if (side === 'start') start = anchor - length
  else if (side === 'none') start = anchor - length / 2
  return round(clampTo(start, 0, limit - length))
}

/** A box of the ratio from the edges a handle leaves, before it is fitted to the image. */
function ratioSize(x: Side, y: Side, e: Edges, was: CropRect, r: number): [number, number] {
  const width = e.right - e.left
  const height = e.bottom - e.top
  // A corner follows whichever edge moved further; a side sets the other axis.
  const isWidthFirst =
    x !== 'none' &&
    (y === 'none' || Math.abs(width - was.width) >= Math.abs(height - was.height) * r)
  return isWidthFirst ? [width, width / r] : [height * r, height]
}

/** The box a fixed-ratio resize gives: the handle's free edges, then fitted to the ratio. */
function keepRatio(
  handle: CropHandle,
  e: Edges,
  was: CropRect,
  { r, W, H }: { r: number; W: number; H: number },
): CropRect {
  const x = axisOf(sideOf(handle, 'w', 'e'), [e.left, e.right], was.x + was.width / 2, W)
  const y = axisOf(sideOf(handle, 'n', 's'), [e.top, e.bottom], was.y + was.height / 2, H)
  let [width, height] = ratioSize(x.side, y.side, e, was, r)
  const scale = Math.min(1, roomOf(x) / width, roomOf(y) / height)
  width *= scale
  height *= scale
  if (width < MIN_CROP_SIZE || height < MIN_CROP_SIZE) {
    const grow = Math.max(MIN_CROP_SIZE / width, MIN_CROP_SIZE / height)
    width *= grow
    height *= grow
  }
  return { x: startOf(x, width), y: startOf(y, height), width: round(width), height: round(height) }
}

// ----- Marks ---------------------------------------------------------------------------

/** The edit with `mark` added on top, with the next id. The new mark's id is `edit.nextId`. */
export function addMark(edit: ImageEdit, mark: NewImageMark): ImageEdit {
  return {
    ...edit,
    marks: [...edit.marks, { ...mark, id: edit.nextId } as ImageMark],
    nextId: edit.nextId + 1,
  }
}

/** The mark with `id`, or `undefined`. */
export function markOf(edit: ImageEdit, id: number | undefined): ImageMark | undefined {
  return id === undefined ? undefined : edit.marks.find(mark => mark.id === id)
}

/** The edit with the mark `id` changed. */
export function updateMark(edit: ImageEdit, id: number, changes: Partial<NewImageMark>): ImageEdit {
  return {
    ...edit,
    marks: edit.marks.map(mark => (mark.id === id ? ({ ...mark, ...changes } as ImageMark) : mark)),
  }
}

/** The edit without the mark `id`. */
export function removeMark(edit: ImageEdit, id: number): ImageEdit {
  return { ...edit, marks: edit.marks.filter(mark => mark.id !== id) }
}

/** About how wide a line of text is, in pixels: Joinery draws marks in the sans-serif font. */
export function textWidth(mark: Pick<TextMark, 'text' | 'size'>): number {
  return Math.max(1, mark.text.length) * mark.size * 0.6
}

function pointsOf(mark: ImageMark): EditPoint[] {
  switch (mark.kind) {
    case 'draw':
      return mark.points
    case 'arrow':
      return [mark.from, mark.to]
    case 'text': {
      const [x, y] = mark.at
      const half = textWidth(mark) / 2
      return [
        [x - half, y - mark.size / 2],
        [x + half, y + mark.size / 2],
      ]
    }
  }
}

/** The box around a mark, in pixels of the oriented image. */
export function markBounds(mark: ImageMark): CropRect {
  const points = pointsOf(mark)
  const xs = points.map(([x]) => x)
  const ys = points.map(([, y]) => y)
  const x = Math.min(...xs)
  const y = Math.min(...ys)
  return {
    x: round(x),
    y: round(y),
    width: round(Math.max(...xs) - x),
    height: round(Math.max(...ys) - y),
  }
}

/**
 * The edit with the mark `id` moved by (`dx`, `dy`) pixels. Its box stays inside the image
 * where it fits.
 */
export function moveMark(edit: ImageEdit, id: number, dx: number, dy: number): ImageEdit {
  const mark = markOf(edit, id)
  if (!mark) return edit
  const { width: W, height: H } = orientedSize(edit)
  const box = markBounds(mark)
  const mx = box.width <= W ? clampTo(dx, -box.x, W - box.x - box.width) : dx
  const my = box.height <= H ? clampTo(dy, -box.y, H - box.y - box.height) : dy
  const shift: PointMap = ([x, y]) => [round(x + mx), round(y + my)]
  return {
    ...edit,
    marks: edit.marks.map(m => (m.id === id ? mapMark(m, shift) : m)),
  }
}

/** The edit with the top left corner of the mark `id`'s box moved to (`x`, `y`). */
export function placeMark(edit: ImageEdit, id: number, x: number, y: number): ImageEdit {
  const mark = markOf(edit, id)
  if (!mark) return edit
  const box = markBounds(mark)
  return moveMark(edit, id, x - box.x, y - box.y)
}

/** The mark under a point, the top one first, or `undefined`. `slop` widens each box. */
export function markAt(edit: ImageEdit, [x, y]: EditPoint, slop = 0): ImageMark | undefined {
  for (let index = edit.marks.length - 1; index >= 0; index--) {
    const mark = edit.marks[index]!
    const box = markBounds(mark)
    if (
      x >= box.x - slop &&
      x <= box.x + box.width + slop &&
      y >= box.y - slop &&
      y <= box.y + box.height + slop
    ) {
      return mark
    }
  }
  return undefined
}

/** A mark's size, scaled to the image: a line's width, an arrow's length and a text's size. */
export function markSizes(edit: ImageEdit): { line: number; arrow: number; text: number } {
  const { width, height } = orientedSize(edit)
  const side = Math.min(width, height)
  return {
    line: Math.max(2, round(side / 120)),
    arrow: Math.max(16, round(side / 4)),
    text: Math.max(12, round(side / 12)),
  }
}

// ----- Filters -------------------------------------------------------------------------

/** Which filter: `brightness` or `contrast`. */
export type ImageFilter = 'brightness' | 'contrast'

/** The edit with a filter set, kept between -100 and 100. */
export function setImageFilter(edit: ImageEdit, filter: ImageFilter, value: number): ImageEdit {
  return { ...edit, [filter]: round(clampTo(value, FILTER_MIN, FILTER_MAX)) }
}

/** The CSS (and canvas) `filter` for the edit's brightness and contrast, or `none`. */
export function filterOf(edit: Pick<ImageEdit, 'brightness' | 'contrast'>): string {
  const parts: string[] = []
  if (edit.brightness) parts.push(`brightness(${(100 + edit.brightness) / 100})`)
  if (edit.contrast) parts.push(`contrast(${(100 + edit.contrast) / 100})`)
  return parts.length ? parts.join(' ') : 'none'
}

/** Whether the edit changes anything. */
export function isEdited(edit: ImageEdit): boolean {
  const start = createImageEdit(edit.width, edit.height)
  return (
    edit.rotation !== start.rotation ||
    edit.flipped !== start.flipped ||
    edit.marks.length > 0 ||
    edit.brightness !== 0 ||
    edit.contrast !== 0 ||
    edit.crop.x !== start.crop.x ||
    edit.crop.y !== start.crop.y ||
    edit.crop.width !== start.crop.width ||
    edit.crop.height !== start.crop.height
  )
}

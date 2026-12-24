import { isString } from '@sindresorhus/is'
import { waitForPromise } from '@ember/test-waiters'
import { filterOf, orientedSize, type ImageEdit, type ImageMark } from './edit.ts'

/** What `drawImageEdit()` draws. */
export interface DrawOptions {
  /** Draw only the crop, at its own size. Default `false`: the whole oriented image. */
  crop?: boolean
  /** Leave the marks out. Default `false`. */
  withoutMarks?: boolean
}

type MarkOf<K extends ImageMark['kind']> = Extract<ImageMark, { kind: K }>

function drawLine(context: CanvasRenderingContext2D, mark: MarkOf<'draw'>): void {
  const [first, ...rest] = mark.points
  if (!first) return
  context.lineWidth = mark.width
  context.beginPath()
  context.moveTo(first[0], first[1])
  // One point is a dot: a line to itself, which the round cap draws.
  for (const [x, y] of rest.length ? rest : [first]) context.lineTo(x, y)
  context.stroke()
}

function drawArrow(context: CanvasRenderingContext2D, mark: MarkOf<'arrow'>): void {
  const [x1, y1] = mark.from
  const [x2, y2] = mark.to
  const angle = Math.atan2(y2 - y1, x2 - x1)
  const head = mark.width * 4
  context.lineWidth = mark.width
  context.beginPath()
  context.moveTo(x1, y1)
  context.lineTo(x2, y2)
  context.stroke()
  context.beginPath()
  context.moveTo(x2, y2)
  for (const side of [angle - Math.PI / 6, angle + Math.PI / 6]) {
    context.lineTo(x2 - head * Math.cos(side), y2 - head * Math.sin(side))
  }
  context.closePath()
  context.fill()
}

function drawText(context: CanvasRenderingContext2D, mark: MarkOf<'text'>): void {
  context.font = `600 ${mark.size}px ui-sans-serif, system-ui, sans-serif`
  context.textAlign = 'center'
  context.textBaseline = 'middle'
  context.fillText(mark.text, mark.at[0], mark.at[1])
}

function drawMark(context: CanvasRenderingContext2D, mark: ImageMark): void {
  context.save()
  context.strokeStyle = mark.color
  context.fillStyle = mark.color
  context.lineCap = 'round'
  context.lineJoin = 'round'
  if (mark.kind === 'draw') drawLine(context, mark)
  else if (mark.kind === 'arrow') drawArrow(context, mark)
  else drawText(context, mark)
  context.restore()
}

/** Sets a size only when it changes: setting it clears the canvas. */
function resize(canvas: HTMLCanvasElement, { width, height }: { width: number; height: number }) {
  if (canvas.width !== width) canvas.width = width
  if (canvas.height !== height) canvas.height = height
}

/** Draws the picture, turned, flipped and filtered. */
function drawPicture(
  context: CanvasRenderingContext2D,
  image: CanvasImageSource,
  edit: ImageEdit,
): void {
  const { width, height } = orientedSize(edit)
  context.save()
  context.filter = filterOf(edit)
  context.translate(width / 2, height / 2)
  context.rotate((edit.rotation * Math.PI) / 180)
  if (edit.flipped) context.scale(-1, 1)
  context.drawImage(image, -edit.width / 2, -edit.height / 2, edit.width, edit.height)
  context.restore()
}

/**
 * Draws `image` with its edits on `canvas`, and sizes the canvas to fit: the oriented image
 * with its filters, then the marks (which the filters leave alone). With `crop`, only the
 * crop.
 */
export function drawImageEdit(
  canvas: HTMLCanvasElement,
  image: CanvasImageSource,
  edit: ImageEdit,
  { crop = false, withoutMarks = false }: DrawOptions = {},
): void {
  const { width, height } = orientedSize(edit)
  const box = crop ? edit.crop : { x: 0, y: 0, width, height }
  resize(canvas, box)
  const context = canvas.getContext('2d')
  if (!context) return
  context.setTransform(1, 0, 0, 1, 0, 0)
  context.clearRect(0, 0, box.width, box.height)
  context.translate(-box.x, -box.y)

  drawPicture(context, image, edit)

  if (!withoutMarks) for (const mark of edit.marks) drawMark(context, mark)
}

async function encode(
  image: CanvasImageSource,
  edit: ImageEdit,
  type: string,
  quality: number | undefined,
): Promise<Blob> {
  const canvas = document.createElement('canvas')
  drawImageEdit(canvas, image, edit, { crop: true })
  return new Promise((resolve, reject) =>
    canvas.toBlob(
      blob => (blob ? resolve(blob) : reject(new Error('The image could not be encoded.'))),
      type,
      quality,
    ),
  )
}

/**
 * The edited image, as a file: the crop of the oriented image, with its filters and marks,
 * encoded as `type` (PNG by default). `settled()` waits for it.
 *
 *   const blob = await renderImageEdit(image, edit, { type: 'image/jpeg', quality: 0.9 })
 */
export function renderImageEdit(
  image: CanvasImageSource,
  edit: ImageEdit,
  { type = 'image/png', quality }: { type?: string; quality?: number } = {},
): Promise<Blob> {
  return waitForPromise(encode(image, edit, type, quality))
}

/**
 * Loads an image from a URL or a `Blob`, and resolves once it is decoded. A `Blob` goes
 * through an object URL, which it revokes once the image has loaded. `settled()` waits for it.
 */
export function loadEditImage(src: string | Blob): Promise<HTMLImageElement> {
  const image = new Image()
  const url = isString(src) ? src : URL.createObjectURL(src)
  if (isString(src)) image.crossOrigin = 'anonymous'
  image.src = url
  const loaded = image.decode().then(
    () => {
      if (!isString(src)) URL.revokeObjectURL(url)
      return image
    },
    (error: unknown) => {
      if (!isString(src)) URL.revokeObjectURL(url)
      throw error
    },
  )
  return waitForPromise(loaded)
}

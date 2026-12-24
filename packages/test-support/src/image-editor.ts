import { click, fillIn, focus, settled, waitUntil } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { pressKey, type KeyModifiers } from './focus.ts'
import { PanZoomHarness } from './pan-zoom.ts'
import { SliderHarness } from './slider.ts'
import { ToolbarHarness } from './toolbar.ts'
import { accessibleName } from './-private/checkable.ts'
import { pointer, type ClientPoint } from './-private/gesture.ts'

/** A tool of the editor. */
export type ImageEditorToolName = 'crop' | 'draw' | 'arrow' | 'text'

/** A side or a corner of the crop box, or `move` for the box itself. */
export type ImageEditorHandle = 'n' | 'ne' | 'e' | 'se' | 's' | 'sw' | 'w' | 'nw' | 'move'

/** The toolbar's buttons, by part name. */
export type ImageEditorButton =
  | 'rotate-left'
  | 'rotate-right'
  | 'flip-horizontal'
  | 'flip-vertical'
  | 'undo'
  | 'redo'
  | 'reset'
  | 'save'

/** A rectangle of the image, in its pixels. */
export interface ImageEditorRect {
  x: number
  y: number
  width: number
  height: number
}

/** A point of the image, in its pixels. */
export type ImageEditorPoint = [number, number]

/** A mark in the list: its id, its name and whether it is selected. */
export interface ImageEditorMarkItem {
  id: number
  name: string
  selected: boolean
}

/**
 * Drives an `<ImageEditor>` from `@ember-joinery/ember`: its toolbar, the crop's handles and
 * fields, the filters, the marks, and the pointer on the image. Positions are in pixels of the
 * oriented image (after a rotation, before the crop), as the editor's fields show them.
 *
 *   const editor = new ImageEditorHarness('avatar') // <ImageEditor @name="avatar">
 *   await editor.waitForImage()
 *   await editor.setRatio('1:1')
 *   await editor.setCrop({ width: 200 })
 *   assert.deepEqual(editor.crop, { x: 0, y: 0, width: 200, height: 200 })
 *   await editor.save()
 */
export class ImageEditorHarness extends Harness {
  static override component = 'image-editor'

  /** `loading`, `ready` or `error`. */
  get state(): string | null {
    return this.element.getAttribute('data-state')
  }

  get isReady(): boolean {
    return this.state === 'ready'
  }

  /** Its accessible name (the region's `aria-label`). */
  get label(): string {
    return accessibleName(this.element)
  }

  /** Waits until the image has loaded, or failed to. */
  async waitForImage(): Promise<void> {
    await waitUntil(() => this.state !== 'loading', { timeout: 5000 })
    await settled()
  }

  // ----- Parts ---------------------------------------------------------------------------

  /** The toolbar of its tools and actions. */
  get toolbar(): ToolbarHarness {
    return this.child(ToolbarHarness)
  }

  /** The pan and zoom view the image is in. */
  get view(): PanZoomHarness {
    return this.child(PanZoomHarness)
  }

  /** The element the image and its boxes are on: the oriented image, at its own size. */
  get stage(): HTMLElement {
    return this.part('stage')
  }

  /** The `<canvas>` that shows the image with its edits. */
  get canvas(): HTMLCanvasElement {
    return this.part<HTMLCanvasElement>('canvas')
  }

  /** The size of the oriented image, in pixels. */
  get imageSize(): { width: number; height: number } {
    return {
      width: Number(this.stage.getAttribute('data-width')),
      height: Number(this.stage.getAttribute('data-height')),
    }
  }

  /** One of the toolbar's buttons. */
  button(name: ImageEditorButton): HTMLElement {
    return this.part(name)
  }

  /** Whether a toolbar button can act now (it is not `aria-disabled`). */
  isEnabled(name: ImageEditorButton): boolean {
    return this.button(name).getAttribute('aria-disabled') !== 'true'
  }

  /** The text the live region last announced. */
  get announcement(): string {
    return this.part('status').textContent?.trim() ?? ''
  }

  // ----- Tools and actions ---------------------------------------------------------------

  /** The tool's toggle. */
  toolButton(tool: ImageEditorToolName): HTMLElement {
    return this.part('tool', tool)
  }

  /** The tool that is on: the pressed toggle. */
  get tool(): ImageEditorToolName | null {
    const pressed = this.parts('tool').find(
      element => element.getAttribute('aria-pressed') === 'true',
    )
    return (pressed?.getAttribute('data-test-jn-value') as ImageEditorToolName) ?? null
  }

  async chooseTool(tool: ImageEditorToolName): Promise<void> {
    await click(this.toolButton(tool))
  }

  /** Clicks one of the toolbar's buttons. */
  async clickButton(name: ImageEditorButton): Promise<void> {
    await click(this.button(name))
  }

  async rotateLeft(): Promise<void> {
    await this.clickButton('rotate-left')
  }

  async rotateRight(): Promise<void> {
    await this.clickButton('rotate-right')
  }

  async flipHorizontal(): Promise<void> {
    await this.clickButton('flip-horizontal')
  }

  async flipVertical(): Promise<void> {
    await this.clickButton('flip-vertical')
  }

  async undo(): Promise<void> {
    await this.clickButton('undo')
  }

  async redo(): Promise<void> {
    await this.clickButton('redo')
  }

  async reset(): Promise<void> {
    await this.clickButton('reset')
  }

  /** Presses Save and waits for the image to be encoded and handed to `@onSave`. */
  async save(): Promise<void> {
    await this.clickButton('save')
    await settled()
  }

  // ----- The crop ------------------------------------------------------------------------

  /** The crop, read from its fields. */
  get crop(): ImageEditorRect {
    const read = (part: string) => Number(this.part<HTMLInputElement>(part).value)
    return {
      x: read('crop-x'),
      y: read('crop-y'),
      width: read('crop-width'),
      height: read('crop-height'),
    }
  }

  /** The aspect ratio's `<select>`. */
  get ratioSelect(): HTMLSelectElement {
    return this.part<HTMLSelectElement>('ratio')
  }

  /** The aspect ratio: `free`, `1:1`, `4:3` or `16:9`. */
  get ratio(): string {
    return this.ratioSelect.value
  }

  async setRatio(ratio: string): Promise<void> {
    await fillIn(this.ratioSelect, ratio)
  }

  /**
   * Types each given value into its crop field, as a user does. The size goes first, then the
   * position, since a box as wide as the image has no room to move.
   */
  async setCrop(values: Partial<ImageEditorRect>): Promise<void> {
    for (const key of ['width', 'height', 'x', 'y'] as const) {
      const value = values[key]
      if (value !== undefined) await fillIn(this.part(`crop-${key}`), String(value))
    }
  }

  /** A crop handle, while the crop tool is on, or `null`. */
  handle(name: ImageEditorHandle): HTMLElement | null {
    return this.queryPart('handle', name)
  }

  /** The accessible name of each crop handle, in order. */
  get handleLabels(): string[] {
    return this.parts('handle').map(handle => accessibleName(handle))
  }

  /** Focuses a crop handle and presses a key on it. Returns whether the editor used the key. */
  async pressOnHandle(
    name: ImageEditorHandle,
    key: string,
    modifiers?: KeyModifiers,
  ): Promise<boolean> {
    const handle = this.handle(name)
    if (!handle) throw new Error(`${this} shows no "${name}" handle (tool ${this.tool})`)
    await focus(handle)
    return pressKey(key, modifiers)
  }

  /** Drags a crop handle by (`dx`, `dy`) pixels of the image, and lets go. */
  async dragHandle(name: ImageEditorHandle, dx: number, dy: number): Promise<void> {
    const handle = this.handle(name)
    if (!handle) throw new Error(`${this} shows no "${name}" handle (tool ${this.tool})`)
    await this.#drag(handle, this.#centerOf(handle), dx, dy)
  }

  // ----- Filters -------------------------------------------------------------------------

  /** The brightness slider. */
  get brightnessSlider(): SliderHarness {
    return this.child(SliderHarness, 'brightness')
  }

  /** The contrast slider. */
  get contrastSlider(): SliderHarness {
    return this.child(SliderHarness, 'contrast')
  }

  get brightness(): number {
    return this.brightnessSlider.value[0] ?? 0
  }

  get contrast(): number {
    return this.contrastSlider.value[0] ?? 0
  }

  async #setSlider(slider: SliderHarness, value: number): Promise<void> {
    await slider.focus()
    let current = slider.value[0] ?? 0
    while (Math.abs(value - current) >= 10) {
      await slider.press(value > current ? 'PageUp' : 'PageDown')
      current = slider.value[0] ?? 0
    }
    while (current !== value) {
      await slider.press(value > current ? 'ArrowRight' : 'ArrowLeft')
      current = slider.value[0] ?? 0
    }
  }

  /** Moves the brightness slider to `value`, with its keys. */
  async setBrightness(value: number): Promise<void> {
    await this.#setSlider(this.brightnessSlider, value)
  }

  /** Moves the contrast slider to `value`, with its keys. */
  async setContrast(value: number): Promise<void> {
    await this.#setSlider(this.contrastSlider, value)
  }

  // ----- Marks ---------------------------------------------------------------------------

  /** The marks in the list, in the order they were added. */
  get marks(): ImageEditorMarkItem[] {
    return this.parts('mark').map(element => ({
      id: Number(element.getAttribute('data-test-jn-value')),
      name: element.textContent?.trim() ?? '',
      selected: element.getAttribute('aria-pressed') === 'true',
    }))
  }

  /** The name of each mark, in order. */
  get markNames(): string[] {
    return this.marks.map(mark => mark.name)
  }

  /** The selected mark's name, or `null`. */
  get selectedMark(): string | null {
    return this.marks.find(mark => mark.selected)?.name ?? null
  }

  /** The selected mark's box on the image, which takes its drag and its keys, or `null`. */
  get markBox(): HTMLElement | null {
    return this.queryPart('mark-box')
  }

  /** The top left corner of the selected mark, read from its fields. */
  get markPosition(): ImageEditorPoint | null {
    const x = this.queryPart<HTMLInputElement>('mark-x')
    const y = this.queryPart<HTMLInputElement>('mark-y')
    return x && y ? [Number(x.value), Number(y.value)] : null
  }

  /** The selected text mark's words, or `null`. */
  get markText(): string | null {
    return this.queryPart<HTMLInputElement>('mark-text')?.value ?? null
  }

  #markButton(name: string): HTMLElement {
    const element = this.parts('mark').find(button => button.textContent?.trim() === name)
    if (!element)
      throw new Error(`${this} has no mark named "${name}" (${this.markNames.join(', ')})`)
    return element
  }

  /** Presses "Add arrow": an arrow at the middle of the image. */
  async addArrow(): Promise<void> {
    await click(this.part('add-arrow'))
  }

  /** Presses "Add text": a text at the middle of the image. With `text`, types it in. */
  async addText(text?: string): Promise<void> {
    await click(this.part('add-text'))
    if (text !== undefined) await this.setMarkText(text)
  }

  /** Selects a mark by its name in the list, such as `Arrow 1`. */
  async selectMark(name: string): Promise<void> {
    await click(this.#markButton(name))
  }

  /** Deletes a mark with its button in the list. */
  async deleteMark(name: string): Promise<void> {
    const id = this.#markButton(name).getAttribute('data-test-jn-value')!
    await click(this.part('delete-mark', id))
  }

  /** Types a position into the selected mark's fields. */
  async moveMarkTo(x: number, y: number): Promise<void> {
    await fillIn(this.part('mark-x'), String(x))
    await fillIn(this.part('mark-y'), String(y))
  }

  /** Types the selected text mark's words. */
  async setMarkText(text: string): Promise<void> {
    await fillIn(this.part('mark-text'), text)
  }

  /** Focuses the selected mark's box and presses a key on it. */
  async pressOnMark(key: string, modifiers?: KeyModifiers): Promise<boolean> {
    const box = this.markBox
    if (!box) throw new Error(`${this} has no selected mark on the image (tool ${this.tool})`)
    await focus(box)
    return pressKey(key, modifiers)
  }

  // ----- The pointer on the image --------------------------------------------------------

  /** Where a point of the image is on the screen. */
  clientPoint([x, y]: ImageEditorPoint): ClientPoint {
    const box = this.stage.getBoundingClientRect()
    const { width, height } = this.imageSize
    return {
      clientX: box.left + (x / width) * box.width,
      clientY: box.top + (y / height) * box.height,
    }
  }

  #centerOf(element: Element): ImageEditorPoint {
    const box = element.getBoundingClientRect()
    const stage = this.stage.getBoundingClientRect()
    const { width, height } = this.imageSize
    return [
      ((box.left + box.width / 2 - stage.left) / stage.width) * width,
      ((box.top + box.height / 2 - stage.top) / stage.height) * height,
    ]
  }

  async #drag(
    target: Element,
    from: ImageEditorPoint,
    dx: number,
    dy: number,
    steps = 3,
  ): Promise<void> {
    pointer(target, 'pointerdown', this.clientPoint(from))
    await settled()
    for (let step = 1; step <= steps; step++) {
      const at: ImageEditorPoint = [from[0] + (dx * step) / steps, from[1] + (dy * step) / steps]
      pointer(target, 'pointermove', this.clientPoint(at))
      await settled()
    }
    pointer(target, 'pointerup', this.clientPoint([from[0] + dx, from[1] + dy]))
    await settled()
  }

  /**
   * Clicks the image at a point, with no drag: the single-pointer way to add a mark. With the
   * draw tool, each click adds a point to the selected line.
   */
  async clickAt(point: ImageEditorPoint): Promise<void> {
    const at = this.clientPoint(point)
    pointer(this.#targetAt(point), 'pointerdown', at)
    await settled()
    pointer(this.#targetAt(point), 'pointerup', at)
    await settled()
  }

  /** Drags on the image from `from` through each point of `to`, and lets go: a line, an arrow or a move. */
  async dragOnImage(from: ImageEditorPoint, ...to: ImageEditorPoint[]): Promise<void> {
    const target = this.#targetAt(from)
    pointer(target, 'pointerdown', this.clientPoint(from))
    await settled()
    for (const point of to) {
      pointer(target, 'pointermove', this.clientPoint(point))
      await settled()
    }
    pointer(target, 'pointerup', this.clientPoint(to.at(-1) ?? from))
    await settled()
  }

  /** Drags the selected mark's box by (`dx`, `dy`) pixels of the image. */
  async dragMark(dx: number, dy: number): Promise<void> {
    const box = this.markBox
    if (!box) throw new Error(`${this} has no selected mark on the image (tool ${this.tool})`)
    await this.#drag(box, this.#centerOf(box), dx, dy)
  }

  /** The element a pointer at `point` presses: what the browser finds there, in the stage. */
  #targetAt(point: ImageEditorPoint): Element {
    const { clientX, clientY } = this.clientPoint(point)
    const found = document.elementFromPoint(clientX, clientY)
    return found && this.stage.contains(found) ? found : this.canvas
  }
}

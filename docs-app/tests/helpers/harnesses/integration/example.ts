import { getRootElement, select, triggerKeyEvent } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The `<Example>` frame: its tabs, its code, its switchers and its preview. */
export class ExampleHarness extends Harness {
  /** The test's root element. */
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  #first<E extends Element = HTMLElement>(
    selector: string,
    within: Document | Element = this.element,
  ): E | null {
    return within.querySelector<E>(selector)
  }

  #all<E extends Element = HTMLElement>(
    selector: string,
    within: Document | Element = this.element,
  ): E[] {
    return [...within.querySelectorAll<E>(selector)]
  }

  /** The outer element of the example's frame. */
  get container(): HTMLElement | null {
    return this.#first('.example')
  }

  /** The title of the example with this name. */
  titleOf(name: string): HTMLElement | null {
    return this.#first(`[data-test-example="${name}"] .example-title`)
  }

  /** Every tab of the frame. */
  get tabs(): HTMLElement[] {
    return this.#all('[role="tab"]')
  }

  /** The tab with `data-test-example-tab="<name>"`. */
  tab(name: string): HTMLElement | null {
    return this.#first(`[data-test-example-tab="${name}"]`)
  }

  /** The panel the tabs control. */
  get tabPanel(): HTMLElement | null {
    return this.#first('[role="tabpanel"]')
  }

  /** The bar that holds the tabs and the switchers. */
  get bar(): HTMLElement | null {
    return this.#first('.example-bar')
  }

  /** The frame's control with `data-test-example-<name>`, as `rtl` or `dark`. */
  control(name: string): HTMLElement | null {
    return this.#first(`[data-test-example-${name}]`)
  }

  /** The width preset with this value, as `fit` or `375`. */
  widthPreset(width: string): HTMLElement | null {
    return this.#first(`[data-test-example-width="${width}"]`)
  }

  /** The preview, where the example renders in the page. */
  get preview(): HTMLElement | null {
    return this.#first('.example-preview')
  }

  /** The first `<button>` in the preview. */
  get previewButton(): HTMLElement | null {
    return this.#first('.example-preview button')
  }

  /** The component in the preview with this `data-slot`. */
  slotInPreview(slot: string): HTMLElement | null {
    return this.#first(`.example-preview [data-slot="${slot}"]`)
  }

  /** The card of a chart example, right in the preview. */
  get previewCard(): HTMLElement | null {
    return this.#first('.example-preview > [data-slot="card"]')
  }

  /** The surface a chart in the preview draws on. */
  get chartSurface(): SVGElement | null {
    return this.#first<SVGElement>('.example-preview [data-slot="chart"] svg.recharts-surface')
  }

  /** The button in the preview with this `data-size`. */
  buttonOfSize(size: string): HTMLElement | null {
    return this.#first(`.example-preview [data-size="${size}"]`)
  }

  /** The note the frame shows for an example that does not exist. */
  get missingAlert(): HTMLElement | null {
    return this.#first('.example-missing[role="alert"]')
  }

  /** The code the Template and Test tabs show. */
  get code(): HTMLElement | null {
    return this.#first('.example-code')
  }

  /** Every code block that Shiki highlighted. */
  get highlightedBlocks(): HTMLElement[] {
    return this.#all('.example-code pre.shiki')
  }

  /** The label of the first file the Template tab shows. */
  get fileLabel(): HTMLElement | null {
    return this.#first('.example-file')
  }

  /** The names of the files the Template tab shows, in order. */
  get fileNames(): string[] {
    return this.#all('.example-file').map(file => file.textContent!.trim())
  }

  /** The Copy button. */
  get copyButton(): HTMLElement | null {
    return this.#first('.example-copy')
  }

  /** The status that tells a screen reader the code is copied. */
  get copiedStatus(): HTMLElement | null {
    return this.#first('.example-copied[role="status"]')
  }

  /** The guide's prose around the example. */
  get guideProse(): HTMLElement | null {
    return this.#first('.guide-prose')
  }

  /** The table the test puts in the guide's prose. */
  get proseTable(): HTMLElement | null {
    return this.#first('table[data-test-prose]')
  }

  /** The header cell of the table in the guide's prose. */
  get proseHeaderCell(): HTMLElement | null {
    return this.#first('[data-test-prose] th')
  }

  /** The inline code in the table in the guide's prose. */
  get proseCode(): HTMLElement | null {
    return this.#first('[data-test-prose] code')
  }

  /** The link the test puts in the guide's prose. */
  get proseLink(): HTMLElement | null {
    return this.#first('a[data-test-prose]')
  }

  /** The table that `addStageElements()` puts in the preview. */
  get stageTable(): HTMLElement | null {
    return this.#first('table[data-test-stage]')
  }

  /** The header cell of the table in the preview. */
  get stageHeaderCell(): HTMLElement | null {
    return this.#first('[data-test-stage] th')
  }

  /** The data cell of the table in the preview. */
  get stageCell(): HTMLElement | null {
    return this.#first('[data-test-stage] td')
  }

  /** The inline code in the table in the preview. */
  get stageCode(): HTMLElement | null {
    return this.#first('[data-test-stage] code')
  }

  /** The heading that `addStageElements()` puts in the preview. */
  get stageHeading(): HTMLElement | null {
    return this.#first('h2[data-test-stage]')
  }

  /** The link that `addStageElements()` puts in the preview. */
  get stageLink(): HTMLElement | null {
    return this.#first('a[data-test-stage]')
  }

  /** The padded box that `addStageElements()` puts in the preview. */
  get stageBox(): HTMLElement | null {
    return this.#first('[data-test-stage-box]')
  }

  /** The link with the `probe` class. */
  get probeLink(): HTMLElement | null {
    return this.#first('a.probe')
  }

  /** The button with the `probe` class. */
  get probeButton(): HTMLElement | null {
    return this.#first('button.probe')
  }

  /** The `<iframe>` a block or a width preset shows the preview in. */
  get frame(): HTMLIFrameElement | null {
    return this.#first<HTMLIFrameElement>('iframe')
  }

  /** The `<iframe>` of the width preset with this value. */
  frameOfWidth(width: string): HTMLIFrameElement | null {
    return this.#first<HTMLIFrameElement>(`iframe[width="${width}"]`)
  }

  #frameDocument(frame: HTMLIFrameElement | null): Document | null {
    return frame?.contentDocument ?? null
  }

  /** The component with this `data-slot` in a frame's page. */
  slotInFrame(slot: string, frame: HTMLIFrameElement | null = this.frame): HTMLElement | null {
    const doc = this.#frameDocument(frame)
    return doc ? this.#first(`[data-slot="${slot}"]`, doc) : null
  }

  /** The preview in a frame's page. */
  previewInFrame(frame: HTMLIFrameElement | null = this.frame): HTMLElement | null {
    const doc = this.#frameDocument(frame)
    return doc ? this.#first('.example-preview', doc) : null
  }

  /** The desktop panel of a sidebar in a frame's page. */
  sidebarPanelInFrame(frame: HTMLIFrameElement | null = this.frame): HTMLElement | null {
    const doc = this.#frameDocument(frame)
    return doc ? this.#first('.jn-sidebar', doc) : null
  }

  /** The form in a frame's page. */
  formInFrame(frame: HTMLIFrameElement | null = this.frame): HTMLFormElement | null {
    const doc = this.#frameDocument(frame)
    return doc ? this.#first<HTMLFormElement>('form', doc) : null
  }

  /** The inputs of a form. */
  inputsOf(form: HTMLFormElement): HTMLInputElement[] {
    return this.#all<HTMLInputElement>('input', form)
  }

  /** The links in a frame's page that go to `#`. */
  hashLinksIn(doc: Document): HTMLAnchorElement[] {
    return this.#all<HTMLAnchorElement>('a[href="#"]', doc)
  }

  /** The value the preview sets for a custom property. */
  previewToken(property: string): string {
    return this.preview!.style.getPropertyValue(property)
  }

  /** Puts the kinds of element a Table, Typography or Breadcrumb example renders in the preview. */
  addStageElements(): void {
    this.preview!.insertAdjacentHTML(
      'beforeend',
      `<table data-test-stage><tbody><tr><th>Stage</th><td><code>stage</code></td></tr></tbody></table>
       <h2 data-test-stage>A heading</h2>
       <a href="#stage" data-test-stage>a link</a>
       <div data-test-stage-box style="width: 100px; padding: 10px"></div>`,
    )
  }

  /** Opens a tab. */
  async openTab(name: string): Promise<void> {
    await this.locate(this.tab(name)).click()
  }

  /** Sends a `keydown` of `key` to a tab. */
  async pressOnTab(name: string, key: string): Promise<void> {
    await triggerKeyEvent(this.tab(name)!, 'keydown', key)
  }

  /** Clicks the Copy button. */
  async copy(): Promise<void> {
    await this.locate(this.copyButton).click()
  }

  /** Clicks the frame's control with `data-test-example-<name>`. */
  async clickControl(name: string): Promise<void> {
    await this.locate(this.control(name)).click()
  }

  /** Clicks the width preset with this value. */
  async pickWidth(width: string): Promise<void> {
    await this.locate(this.widthPreset(width)).click()
  }

  /** Picks a value in the switcher with `data-test-example-<name>`, as `style` or `radius`. */
  async pick(name: string, value: string): Promise<void> {
    await select(this.control(name)!, value)
  }
}

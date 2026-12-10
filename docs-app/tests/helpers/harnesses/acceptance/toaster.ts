import { getRootElement, select } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

const FRAME = '[data-test-example="sonner-demo"]'

/** The Sonner page: the guide's toaster stage and the controls of the demo's frame. */
export class ToasterPageHarness extends Harness {
  /** The test's root element. */
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The stage the guide renders the toaster in. */
  get stage(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('.guide-toaster')
  }

  /** The control of the demo's frame with `data-test-example-<name>`. */
  control(name: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`${FRAME} [data-test-example-${name}]`)
  }

  /** The demo's button, in its preview. */
  get demoButton(): HTMLElement {
    return this.element.querySelector<HTMLElement>(
      `${FRAME} .example-preview [data-slot="button"]`,
    )!
  }

  /** Picks a style in the style switcher of the demo's frame. */
  async pickStyle(style: string): Promise<void> {
    await select(this.control('style')!, style)
  }

  /** Clicks the control of the demo's frame with `data-test-example-<name>`. */
  async clickControl(name: string): Promise<void> {
    await this.locate(this.control(name)).click()
  }
}

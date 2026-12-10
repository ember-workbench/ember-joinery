import { getRootElement } from '@ember/test-helpers'
import { Harness, ToasterHarness } from '@ember-joinery/test-support'

/** The rendered example as a whole, with its own Save button. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The Save button. */
  get save(): HTMLElement {
    return this.element.querySelector('button')!
  }
}

/** The toaster, with the icon of its newest toast. */
export class HeadlessToaster extends ToasterHarness {
  /** The SVG in the newest toast's icon. */
  get successIcon(): SVGElement | null {
    return this.toast().icon?.querySelector('svg') ?? null
  }
}

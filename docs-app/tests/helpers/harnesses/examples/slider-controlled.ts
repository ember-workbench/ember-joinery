import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The rendered example as a whole, with the range it shows beside the label. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The text that shows the range. */
  get shown(): HTMLElement {
    return this.element.querySelector('.text-muted-foreground')!
  }
}

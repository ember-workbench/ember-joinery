import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The test's root, with the box that sets the example's width. */
export class Page extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** Sets the width of the box, and waits for the next frame. */
  async resize(width: string): Promise<void> {
    this.element.querySelector<HTMLElement>('[data-test-width]')!.style.width = width
    await new Promise(requestAnimationFrame)
  }
}

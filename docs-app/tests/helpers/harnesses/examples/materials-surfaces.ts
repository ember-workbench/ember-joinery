import { Harness } from '@ember-joinery/test-support'
import { getRootElement } from '@ember/test-helpers'

/** The rendered example as a whole, with its surfaces. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The surfaces of the example, in order. */
  get surfaces(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('.jn-material')]
  }

  /** The material of each surface, in order. */
  get materials(): (string | undefined)[] {
    return this.surfaces.map(surface => surface.dataset['material'])
  }

  /** The element that holds the surfaces. */
  get surfaceRoot(): HTMLElement {
    return this.surfaces[0]!.parentElement!
  }
}

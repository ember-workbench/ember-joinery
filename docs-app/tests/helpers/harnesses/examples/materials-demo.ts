import { getRootElement } from '@ember/test-helpers'
import { DocumentHarness } from '@ember-joinery/test-support'

/** The example's page: its material elements, in order, and the blur layer of each. */
export class MaterialsPage extends DocumentHarness {
  get materials(): HTMLElement[] {
    return [...getRootElement().querySelectorAll<HTMLElement>('.jn-material')]
  }

  /** The `data-material` of each material. */
  get thicknesses(): (string | undefined)[] {
    return this.materials.map(material => material.dataset['material'])
  }

  /** The blur radius, in px, of each material's `::before` layer. */
  get blurs(): (string | undefined)[] {
    return this.materials.map(
      material =>
        /blur\((\d+)px\)/.exec(getComputedStyle(material, '::before').backdropFilter)?.[1],
    )
  }

  /** The `content` of each material's `::before` layer: `none` when there is no layer. */
  get layers(): string[] {
    return this.materials.map(material => getComputedStyle(material, '::before').content)
  }
}

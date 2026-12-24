import { Harness } from '@ember-joinery/test-support'

/** The text a layer shows itself, leaving out the layers inside it. */
export function ownText(element: Element): string {
  return [...element.childNodes]
    .filter(node => node.nodeType === Node.TEXT_NODE)
    .map(node => node.textContent!.trim())
    .join('')
}

/** The example, in a root of the test's own: its layers, each in the target above it. */
export class NestingHarness extends Harness {
  static override component = 'portal-nesting'

  /**
   * The text of each layer, outermost first: the layer rendered in the page's target, then the
   * one rendered in that layer's own target, and so on.
   */
  get layers(): string[] {
    const layers: string[] = []
    let target = this.element.querySelector('.style-wrapper > [data-portal-target]')
    while (target) {
      const layer = target.querySelector(':scope > .popover')
      if (!layer) break
      layers.push(ownText(layer))
      target = layer.querySelector(':scope > [data-portal-target]')
    }
    return layers
  }
}

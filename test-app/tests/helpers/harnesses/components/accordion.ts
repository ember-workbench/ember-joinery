import { AccordionHarness } from '@ember-joinery/test-support'

/** The accordion, with the icons and the inner box of each item. */
export class Faq extends AccordionHarness {
  /** The icons in the item's trigger, in order. */
  iconsOf(value: string): SVGElement[] {
    return [...this.trigger(value).querySelectorAll('svg')]
  }

  /** The icons in the item's trigger with the `accordion-trigger-icon` slot, in order. */
  slotIconsOf(value: string): Element[] {
    return [...this.trigger(value).querySelectorAll('[data-slot="accordion-trigger-icon"]')]
  }

  /** The box inside the item's content. */
  innerOf(value: string): Element {
    return this.content(value).firstElementChild!
  }

  /** The paths an icon draws, to tell which icon an `<svg>` is. */
  drawn(svg: Element | null | undefined): string {
    return [...(svg?.querySelectorAll('path') ?? [])].map(p => p.getAttribute('d')).join(' ')
  }
}

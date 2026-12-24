import { AccordionHarness } from '@ember-joinery/test-support'

/** The accordion, with the chevron that shows on each trigger. */
export class RtlAccordion extends AccordionHarness {
  chevron(value: string): SVGSVGElement | null {
    const icons = [...this.trigger(value).querySelectorAll('svg')]
    return icons.find(svg => getComputedStyle(svg).display !== 'none') ?? null
  }
}

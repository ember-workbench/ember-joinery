import { TraceCollapsibleHarness } from '@ember-joinery/test-support'

/** A trace collapsible, with the first paragraph of its content. */
export class TurnHarness extends TraceCollapsibleHarness {
  get paragraph(): HTMLParagraphElement | null {
    return this.content.querySelector('p')
  }
}

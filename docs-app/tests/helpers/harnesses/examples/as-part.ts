import { click } from '@ember/test-helpers'
import { CollapsibleHarness } from '@ember-joinery/test-support'

/** The example's collapsible. Both elements are its `trigger` part, so it finds both. */
export class AsPartCollapsible extends CollapsibleHarness {
  /** The part's own button: the first trigger. */
  get button(): HTMLElement {
    return this.parts('trigger')[0]!
  }

  /** The link: the second trigger, from the `part` modifier. */
  get link(): HTMLElement {
    return this.parts('trigger')[1]!
  }

  async pressButton(): Promise<void> {
    await click(this.button)
  }

  async pressLink(): Promise<void> {
    await click(this.link)
  }
}

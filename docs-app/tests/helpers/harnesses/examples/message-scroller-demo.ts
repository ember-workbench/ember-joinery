import { InputGroupHarness } from '@ember-joinery/test-support'

/** The composer: its next message, and its layout. */
export class Composer extends InputGroupHarness {
  /** The next message that Send sends. */
  get nextMessage(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[data-status]')!
  }

  /**
   * Whether the composer stacks its block-end addon below its 56px text (a column, as upstream's
   * does), rather than squeezing both into one row.
   */
  get stacks(): boolean {
    const addon = this.addon('block-end')
    return (
      getComputedStyle(this.element).flexDirection === 'column' &&
      this.element.offsetHeight >= 56 + addon.offsetHeight
    )
  }
}

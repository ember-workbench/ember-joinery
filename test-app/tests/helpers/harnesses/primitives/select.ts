import { triggerEvent } from '@ember/test-helpers'
import { SelectHarness } from '@ember-joinery/test-support'

/** The select primitive, with the elements inside its options and the pointer on its buttons. */
export class SelectParts extends SelectHarness {
  /** The indicator part of the option `value`, or `null` while it is not chosen. */
  indicatorOf(value: string): HTMLElement | null {
    return this.option(value).querySelector('[data-test-jn-part="option-indicator"]')
  }

  /** The text of the option `value`: the first `<span>` in it. */
  optionTextOf(value: string): HTMLElement | null {
    return this.option(value).querySelector('span')
  }

  /**
   * Moves a mouse pointer onto the scroll-down button, or off it. The button scrolls on the
   * exact `pointermove` and `pointerleave` events, so this sends those.
   */
  async pointerOnScrollDown(on: boolean): Promise<void> {
    const type = on ? 'pointermove' : 'pointerleave'
    await triggerEvent(this.part('scroll-down-button'), type, { pointerType: 'mouse' })
  }
}

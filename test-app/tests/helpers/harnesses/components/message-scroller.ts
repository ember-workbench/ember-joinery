import { MessageScrollerHarness as BaseMessageScrollerHarness } from '@ember-joinery/test-support'

/** A message scroller, with the spacer in its content and the icon of each button. */
export class MessageScrollerHarness extends BaseMessageScrollerHarness {
  /** The spacer that makes room below an anchored turn. */
  get spacer(): HTMLElement {
    return this.content.querySelector<HTMLElement>('[data-message-scroller-spacer]')!
  }

  /** The icon of the button that scrolls to `direction`. */
  icon(direction: 'start' | 'end' = 'end'): SVGElement {
    return this.button(direction).querySelector('svg')!
  }
}

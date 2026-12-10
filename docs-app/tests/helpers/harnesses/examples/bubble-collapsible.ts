import { CollapsibleHarness } from '@ember-joinery/test-support'

/** The Show more collapsible, with the message text inside its content. */
export class ShowMore extends CollapsibleHarness {
  get message(): HTMLElement {
    return this.content!.querySelector('div')!
  }

  /** The height of the message, as the layout gives it. */
  get messageHeight(): number {
    return this.message.offsetHeight
  }

  /** The message text as it is, white space kept. */
  get messageText(): string {
    return this.message.textContent!
  }
}

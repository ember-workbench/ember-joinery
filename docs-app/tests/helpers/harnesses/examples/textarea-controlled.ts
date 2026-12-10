import { getRootElement } from '@ember/test-helpers'
import { TextareaHarness } from '@ember-joinery/test-support'

/** The message, with the count of characters left that the parent shows. */
export class CountedMessage extends TextareaHarness {
  get left(): HTMLElement {
    return getRootElement().querySelector<HTMLElement>('[data-test-left]')!
  }
}

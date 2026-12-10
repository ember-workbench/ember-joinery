import { InputGroupHarness } from '@ember-joinery/test-support'

/** An input group, with the text in its block-end addon. */
export class InputGroup extends InputGroupHarness {
  get counter(): HTMLElement | null {
    return this.addon('block-end').querySelector<HTMLElement>('[data-test-jn-part="text"]')
  }
}

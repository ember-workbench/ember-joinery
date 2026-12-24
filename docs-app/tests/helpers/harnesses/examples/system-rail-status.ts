import { DocumentHarness } from '@ember-joinery/test-support'

/** The example's page: the line that tells whether the screen has a system rail. */
export class RailStatus extends DocumentHarness {
  get status(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[data-test-rail-status]')!
  }
}

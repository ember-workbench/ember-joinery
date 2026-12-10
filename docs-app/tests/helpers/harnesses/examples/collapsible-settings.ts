import { ButtonHarness } from '@ember-joinery/test-support'

/** The toggle button, with the markup of its icon. */
export class Toggle extends ButtonHarness {
  get iconMarkup(): string {
    return this.element.querySelector('svg')!.innerHTML
  }
}

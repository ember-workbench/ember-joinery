import { NativeFormHarness } from '@ember-joinery/test-support'

/** The form, with the JSON that the example shows after it. */
export class ShownForm extends NativeFormHarness {
  get shown(): unknown {
    return JSON.parse(this.element.parentElement!.querySelector('pre')!.textContent!)
  }
}

import { getRootElement } from '@ember/test-helpers'
import { DocumentHarness } from '@ember-joinery/test-support'

/** The example's page: the button that opens the palette, and the line that shows the command that ran. */
export class ExamplePage extends DocumentHarness {
  get openButton(): HTMLButtonElement {
    return getRootElement().querySelector('button')!
  }

  get ran(): HTMLElement | null {
    return getRootElement().querySelector('[data-test-ran]')
  }
}

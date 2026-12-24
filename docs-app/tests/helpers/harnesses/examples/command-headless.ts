import { getRootElement } from '@ember/test-helpers'
import { DocumentHarness } from '@ember-joinery/test-support'

/** The example's page: the line that shows the page that the user opened. */
export class ExamplePage extends DocumentHarness {
  get opened(): HTMLElement | null {
    return getRootElement().querySelector('[data-test-opened]')
  }
}

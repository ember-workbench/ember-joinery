import { getRootElement } from '@ember/test-helpers'
import { DocumentHarness } from '@ember-joinery/test-support'

/** The test's page, with the text below the code. */
export class ExamplePage extends DocumentHarness {
  get message(): HTMLElement | null {
    return getRootElement().querySelector('.text-center')
  }
}

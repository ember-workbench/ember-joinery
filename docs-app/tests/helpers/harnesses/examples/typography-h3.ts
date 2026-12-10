import { DocumentHarness } from '@ember-joinery/test-support'
import { getRootElement } from '@ember/test-helpers'

/** The test's page, with its sub-heading. */
export class ExamplePage extends DocumentHarness {
  get heading(): HTMLHeadingElement | null {
    return getRootElement().querySelector('h3')
  }
}

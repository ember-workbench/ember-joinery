import { getRootElement } from '@ember/test-helpers'
import { DocumentHarness } from '@ember-joinery/test-support'

/** The example's page: the heading of the section on show. It is beside the bar, not in it. */
export class ExamplePage extends DocumentHarness {
  get sectionHeading(): HTMLHeadingElement | null {
    return getRootElement().querySelector('h3')
  }
}

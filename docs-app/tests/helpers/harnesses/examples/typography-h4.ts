import { DocumentHarness } from '@ember-joinery/test-support'
import { getRootElement } from '@ember/test-helpers'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// a page object reads the elements and the styles the classes give them.
export class ExamplePage extends DocumentHarness {
  get heading(): HTMLHeadingElement {
    return getRootElement().querySelector('h4')!
  }
}

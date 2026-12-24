import { DocumentHarness } from '@ember-joinery/test-support'

/** The example's page: the status line that shows the item the host holds. */
export class ExamplePage extends DocumentHarness {
  get status(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[role="status"]')!
  }
}

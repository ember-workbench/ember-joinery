import { Harness } from '@ember-joinery/test-support'

/** The list the tests render into: a `<ul>` whose rows are its `row` parts. */
export class ListHarness extends Harness {
  static override component = 'list'

  /** The text of each row, in order. */
  get rows(): string[] {
    return this.parts('row').map(row => row.textContent!.trim())
  }

  /** How many rows the list shows. */
  get count(): number {
    return this.parts('row').length
  }

  /** How many elements the list holds right inside it, rows or not. */
  get childCount(): number {
    return this.element.children.length
  }
}

import { RootHarness } from 'test-app/tests/helpers/fixture'

/** The fields that the test renders: their labels, inputs and hints. */
export class FieldsHarness extends RootHarness {
  /** The first label. */
  get label(): HTMLLabelElement {
    return this.element.querySelector('label')!
  }

  /** Every input, in order. */
  get inputs(): HTMLInputElement[] {
    return [...this.element.querySelectorAll('input')]
  }

  /** The element that the first input names with `aria-describedby`. */
  get hint(): HTMLElement | null {
    const id = this.inputs[0]?.getAttribute('aria-describedby')
    return id ? document.getElementById(id) : null
  }
}

import { FieldGroupHarness, FieldHarness } from '@ember-joinery/test-support'

/** A field group, with the line and the content of each separator in it. */
export class SeparatorGroupHarness extends FieldGroupHarness {
  /** The line of a separator. */
  lineOf(separator: Element): Element | null {
    return separator.querySelector('.jn-separator')
  }

  /** The content of a separator, or `null` when it has none. */
  contentOf(separator: Element): HTMLElement | null {
    return separator.querySelector<HTMLElement>('[data-slot="field-separator-content"]')
  }
}

/** A field, with the list its error shows for more than one message. */
export class ErrorListFieldHarness extends FieldHarness {
  /** The list of messages, or `null` when the error shows one message or none. */
  get errorList(): HTMLUListElement | null {
    return this.errorElement?.querySelector('ul') ?? null
  }
}

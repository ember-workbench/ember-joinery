import { Harness } from '@ember-joinery/test-support'
import type { FieldHarness } from '@ember-formwright/test-support'

/** The DOM of `element`, without the ids and names that differ from field to field. */
function markup(element: Element): string {
  return element.outerHTML
    .replace(
      /\s(id|for|name|aria-labelledby|aria-describedby|data-test-fw-control|data-test-jn-owner)="[^"]*"/g,
      '',
    )
    .replace(/<!---->/g, '')
    .replace(/\s+/g, ' ')
    .replace(/> </g, '><')
}

/** A Formwright choice field, read with Joinery's harness readers. */
export class FieldControl extends Harness {
  readonly #field: FieldHarness

  constructor(field: FieldHarness) {
    super()
    this.#field = field
  }

  /** The field's wrapper element. */
  override get element(): HTMLElement {
    return this.#field.element as HTMLElement
  }

  /** The field's radio group (`role="radiogroup"`). */
  get radioGroup(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[role="radiogroup"]')
  }

  /** The DOM of the field's radio group, without the ids and names that differ by field. */
  get radioGroupMarkup(): string {
    return markup(this.radioGroup!)
  }

  /** The label of the first choice in the field's radio group. */
  get radioLabel(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[role="radiogroup"] label')
  }

  /** The label of the first choice in the field's checkbox group. */
  get checkboxLabel(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-slot="checkbox-group"] label')
  }
}

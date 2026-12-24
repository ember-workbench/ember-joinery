import { Harness } from '@ember-joinery/test-support'
import type { FieldHarness } from '@ember-formwright/test-support'

/**
 * Joinery's Field inside a Formwright field: the group that holds the label, the control, the
 * hint and the errors. It reads the parts that the field harness does not name.
 */
export class FieldLayout extends Harness {
  readonly #field: FieldHarness

  constructor(field: FieldHarness) {
    super()
    this.#field = field
  }

  /** The Field: the first `data-slot="field"` in the Formwright field. */
  override get element(): HTMLElement {
    const element = this.#field.element.querySelector<HTMLElement>('[data-slot="field"]')
    if (!element) throw new Error(`no Field found in the field "${this.#field.path}"`)
    return element
  }

  override get exists(): boolean {
    return this.#field.element.querySelector('[data-slot="field"]') !== null
  }

  /** The field's control. */
  get control(): HTMLElement {
    return this.#field.control
  }

  /** The first `<label>` in the Field. */
  get label(): HTMLLabelElement | null {
    return this.element.querySelector('label')
  }

  /** The first element in the Field with the `data-slot` `slot`, or `null`. */
  slot(slot: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`[data-slot="${slot}"]`)
  }

  /** The wrapper of the control, which takes no box. */
  get controlArea(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('.fw-control-area')
  }

  /** The list of errors, when there are several. */
  get errorList(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-slot="field-error"] > ul')
  }

  /** The `data-slot` (or the class) of each child of the Field, in order. */
  get childSlots(): string[] {
    return [...this.element.children].map(
      child => child.getAttribute('data-slot') ?? child.className,
    )
  }

  /** The `data-slot` of each child of the Field's FieldContent, in order. */
  get contentSlots(): (string | null)[] {
    return [...(this.slot('field-content')?.children ?? [])].map(child =>
      child.getAttribute('data-slot'),
    )
  }

  /** The FieldContent of the card that holds `radio`, in a group of choice cards. */
  cardContent(radio: Element): HTMLElement | null {
    return (
      radio
        .closest('[data-slot="field"]')
        ?.querySelector<HTMLElement>('[data-slot="field-content"]') ?? null
    )
  }
}
